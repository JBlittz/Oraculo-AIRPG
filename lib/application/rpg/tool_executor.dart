import '../../engine/character.dart';
import '../../engine/checks.dart';
import '../../engine/combat.dart';
import '../../engine/dice.dart';
import '../../engine/progression.dart';
import '../../engine/skills.dart';
import '../../engine/world.dart';
import '../chat/reply_protocol.dart';

/// Estado mecânico da campanha, alterado pelo executor.
class RpgState {
  RpgState({required this.world, required this.character, this.combat});

  final WorldDefinition world;
  final Character character;
  Combat? combat;
}

/// Resultado de uma rodada de operações.
class ToolRun {
  ToolRun({
    required this.cards,
    required this.needsNarration,
    this.errors = const [],
  });

  /// Linhas do cartão de rolagem, na ordem em que aconteceram.
  final List<String> cards;

  /// Operações recusadas (`Não aplicado (NOME): motivo`). Não viram cartão
  /// nem nova narração: o app só avisa o Mestre, em silêncio.
  final List<String> errors;

  /// O Mestre precisa narrar o desfecho (houve rolagem ou dano).
  final bool needsNarration;

  bool get isEmpty => cards.isEmpty;
}

/// Executa as operações pedidas pelo Mestre com o motor de regras. O Mestre
/// nunca escreve números: tudo o que muda na ficha passa por aqui.
class ToolExecutor {
  ToolExecutor({DiceRoller? roller}) : _roller = roller ?? DiceRoller();

  final DiceRoller _roller;

  static const Set<String> _narrated = {
    'TESTE',
    'ATAQUE',
    'HABILIDADE',
    'DANO',
    'CAIDO',
  };

  /// Operações que o jogador rola na tela (as demais se aplicam sozinhas).
  static const Set<String> rolled = {'TESTE', 'ATAQUE', 'HABILIDADE'};

  ToolRun run(RpgState state, List<ToolCall> calls) {
    final cards = <String>[];
    final errors = <String>[];
    var narrate = false;
    for (final call in calls) {
      try {
        cards.addAll(_dispatch(state, call));
        if (_narrated.contains(call.name)) narrate = true;
      } on RuleViolation catch (e) {
        errors.add('Não aplicado (${call.name}): ${e.message}');
      } on FormatException catch (e) {
        errors.add('Não aplicado (${call.name}): ${e.message}');
      }
    }
    return ToolRun(cards: cards, needsNarration: narrate, errors: errors);
  }

  List<String> _dispatch(RpgState s, ToolCall c) {
    if (s.character.status == CharacterStatus.dead) {
      throw const RuleViolation('O personagem está morto.');
    }
    return switch (c.name) {
      'TESTE' => _test(s, c),
      'ATAQUE' => _attack(s, c),
      'HABILIDADE' => _ability(s, c),
      'INIMIGO' => _enemy(s, c),
      'DANO' => _damage(s, c),
      'CURA' => _heal(s, c),
      'XP' => _xp(s, c),
      'ITEM' => _addItem(s, c),
      'REMOVER' => _removeItem(s, c),
      'EQUIPAR' => _equip(s, c),
      'DESCANSO' => _rest(s, c),
      'FIMCOMBATE' => _endCombat(s, c),
      'ESTADO' => _declare(s, c),
      'CAIDO' => _resolveDowned(s, c),
      'PERICIA' => _improve(s, c),
      _ => throw RuleViolation('Operação desconhecida: ${c.name}.'),
    };
  }

  // ---- formatação ----

  static String signed(int n) => n >= 0 ? '+$n' : '−${-n}';

  static String _natural(D20Test t) => t.rolls.length < 2
      ? '${t.natural}'
      : '${t.natural} (descartou ${t.discarded})';

  static String _verdict(D20Test t) {
    if (t.naturalTwenty) return 'SUCESSO CRÍTICO';
    if (t.naturalOne) return 'FALHA CRÍTICA';
    return t.success ? 'sucesso' : 'falha';
  }

  static int _int(String s, String what) {
    // Tolerante: "PV 100" e "CD: 15" valem como 100 e 15.
    final m = RegExp(r'-?\d+').firstMatch(s.replaceAll('−', '-'));
    final v = m == null ? null : int.tryParse(m.group(0)!);
    if (v == null) throw FormatException('$what inválido: "$s".');
    return v;
  }

  static String _plain(String s) => s.trim().toLowerCase();

  // ---- operações ----

  List<String> _test(RpgState s, ToolCall c) {
    final skill = findSkill(c.arg(0));
    if (skill == null) {
      throw RuleViolation('Perícia inexistente: "${c.arg(0)}".');
    }
    final cd = _int(c.arg(1), 'CD');
    if (cd < minTarget || cd > maxTarget) {
      throw const RuleViolation('A CD deve estar entre 5 e 30.');
    }
    var mode = RollMode.normal;
    var circumstantial = 0;
    for (var i = 2; i < c.args.length; i++) {
      final a = _plain(c.args[i]);
      if (a.startsWith('vantagem')) {
        mode = RollMode.advantage;
      } else if (a.startsWith('desvantagem')) {
        mode = RollMode.disadvantage;
      } else if (a.isNotEmpty) {
        circumstantial = _int(a, 'Bônus circunstancial');
        if (circumstantial.abs() > maxCircumstantial) {
          throw const RuleViolation('O bônus circunstancial vai de −5 a +5.');
        }
      }
    }
    final ch = s.character;
    final prof = ch.proficiencyFor(skill.id);
    final hiddenAdvantage = prof != null && prof.advantage && prof.hidden;
    if (mode == RollMode.normal && prof != null && prof.advantage) {
      mode = RollMode.advantage;
    }
    final modifier =
        ch.skillValue(skill.id) + (prof?.bonus ?? 0) + circumstantial;
    final t = rollD20Test(_roller, modifier: modifier, target: cd, mode: mode);
    final shown = hiddenAdvantage && mode == RollMode.advantage
        ? '${t.natural}'
        : _natural(t);
    final cards = [
      '${skill.label}: $shown ${signed(modifier)} = ${t.total} vs CD $cd — '
          '${_verdict(t)}',
    ];
    final up = ch.recordSkillUse(skill.id);
    if (up != null) {
      cards.add(
        'Treino: ${skill.label} sobe para ${signed(up.newValue)} '
        '(próxima melhora em ${up.nextUses} usos)',
      );
    }
    return cards;
  }

  Combatant _target(RpgState s, ToolCall c, int argIndex) {
    final combat = s.combat;
    if (combat == null) {
      throw const RuleViolation('Não há combate em andamento.');
    }
    final name = c.arg(argIndex);
    final live = combat.enemies.where((e) => e.targetable).toList();
    if (name.isEmpty) {
      if (live.length == 1) return live.first;
      throw const RuleViolation('Diga qual é o alvo.');
    }
    final t = combat.byName(name);
    if (t == null) throw RuleViolation('Alvo inexistente: "$name".');
    if (!t.targetable) throw RuleViolation('${t.name} não pode ser atacado.');
    return t;
  }

  RollMode _modeFrom(ToolCall c, int from) {
    for (var i = from; i < c.args.length; i++) {
      final a = _plain(c.args[i]);
      if (a.startsWith('vantagem')) return RollMode.advantage;
      if (a.startsWith('desvantagem')) return RollMode.disadvantage;
    }
    return RollMode.normal;
  }

  List<String> _attack(RpgState s, ToolCall c) {
    final target = _target(s, c, 0);
    final combat = s.combat!;
    final ch = s.character;
    final r = combat.playerAttack(_roller, ch, target, mode: _modeFrom(c, 1));
    final t = r.attack.test;
    final cards = [
      'Ataque contra ${target.name}: ${_natural(t)} ${signed(r.modifier)} = '
          '${t.total} — ${_verdict(t)}',
    ];
    final dmg = r.attack.damage;
    if (dmg != null) {
      final label = r.attack.critical ? 'Dano crítico' : 'Dano';
      cards.add('$label: ${dmg.toString()} → ${r.dealt} (${r.weaponName})');
      cards.add('${target.name}: ${target.state.label}');
    }
    final up = ch.recordSkillUse(r.skillId);
    if (up != null) {
      cards.add(
        'Treino: ${skillsById[r.skillId]!.label} sobe para '
        '${signed(up.newValue)}',
      );
    }
    cards.addAll(_afterPlayerAction(s));
    return cards;
  }

  List<String> _ability(RpgState s, ToolCall c) {
    final ch = s.character;
    final a = ch.useAbility(c.arg(0));
    final cards = ['${a.name}: −${a.pmCost} PM (${ch.mp}/${ch.maxMp})'];
    final dice = a.damageDice;
    final skillId = a.skillId;
    if (dice != null && skillId != null && s.combat != null) {
      final target = _target(s, c, 1);
      final prof = ch.proficiencyFor(skillId);
      final modifier = ch.skillValue(skillId) + (prof?.bonus ?? 0);
      final atk = rollAttack(
        _roller,
        attackModifier: modifier,
        armorClass: target.armorClass,
        damage: DiceExpression.parse(dice),
        mode: _modeFrom(c, 2),
      );
      final t = atk.test;
      cards.add(
        '${a.name} contra ${target.name}: ${_natural(t)} ${signed(modifier)} '
        '= ${t.total} — ${_verdict(t)}',
      );
      if (atk.damage != null) {
        final dealt = target.takeDamage(atk.damage!.total, a.damageType);
        cards.add(
          '${atk.critical ? 'Dano crítico' : 'Dano'}: ${atk.damage} → '
          '$dealt ${a.damageType}',
        );
        cards.add('${target.name}: ${target.state.label}');
      }
      cards.addAll(_afterPlayerAction(s));
    }
    if (skillId != null) {
      final up = ch.recordSkillUse(skillId);
      if (up != null) {
        cards.add(
          'Treino: ${skillsById[skillId]!.label} sobe para '
          '${signed(up.newValue)}',
        );
      }
    }
    return cards;
  }

  /// Depois da ação do jogador em combate: fim do combate se não sobrou
  /// inimigo em pé; senão cada inimigo age uma vez.
  List<String> _afterPlayerAction(RpgState s) {
    final combat = s.combat;
    if (combat == null) return const [];
    if (!combat.hasActiveEnemy) {
      s.combat = null;
      return ['Combate encerrado: nenhum inimigo em condições de lutar.'];
    }
    final cards = <String>[];
    final ch = s.character;
    final order = combat.order();
    final actors = [...combat.enemies.where((e) => e.canAct)]
      ..sort((a, b) => order.indexOf(a.name).compareTo(order.indexOf(b.name)));
    for (final enemy in actors) {
      if (ch.status != CharacterStatus.active) break;
      final r = combat.enemyAttack(_roller, enemy, ch);
      final t = r.attack.test;
      cards.add(
        '${enemy.name} ataca: ${_natural(t)} ${signed(enemy.attackBonus)} = '
        '${t.total} — ${_verdict(t)}',
      );
      final o = r.outcome;
      if (o != null) {
        final dr = ch.damageReductionFor(enemy.damageType);
        cards.add(
          'Dano em você: ${r.attack.damage} → ${o.raw} ${enemy.damageType}'
          '${dr > 0 ? ' (−$dr RD)' : ''} = ${o.dealt} · PV ${ch.hp}/${ch.maxHp}',
        );
        if (o.becameDowned) {
          cards.add(
            o.devastating
                ? 'Você cai com 0 PV. Golpe devastador: a morte instantânea '
                      'é possível.'
                : 'Você cai com 0 PV.',
          );
        }
      }
    }
    return cards;
  }

  List<String> _enemy(RpgState s, ToolCall c) {
    final name = c.arg(0);
    if (name.isEmpty || name.length > 40) {
      throw const RuleViolation('Nome de inimigo inválido.');
    }
    final hp = _int(c.arg(1), 'PV');
    final ac = _int(c.arg(2), 'CA');
    final atk = _int(c.arg(3), 'Bônus de ataque');
    final dice = DiceExpression.parse(c.arg(4));
    final type = c.arg(5).isEmpty ? 'fisico' : _plain(c.arg(5));
    final init = c.arg(6).isEmpty ? 0 : _int(c.arg(6), 'Iniciativa');
    if (hp < 1 || hp > maxEnemyHp) {
      throw const RuleViolation('PV do inimigo: de 1 a 2000.');
    }
    if (ac < minEnemyAc || ac > maxEnemyAc) {
      throw const RuleViolation('CA do inimigo: de 1 a 40.');
    }
    if (atk < minAttackBonus || atk > maxAttackBonus) {
      throw const RuleViolation('Bônus de ataque: de −5 a +20.');
    }
    if (init < minInitiativeBonus || init > maxInitiativeBonus) {
      throw const RuleViolation('Iniciativa do inimigo: de −5 a +10.');
    }
    final types = s.world.damageTypes;
    final damageType = types.contains(type) ? type : 'fisico';
    final cards = <String>[];
    var combat = s.combat;
    final started = combat == null;
    combat ??= Combat(startedAtTurn: s.character.turn, combatants: []);
    final enemy = Combatant(
      id: '${_plain(name).replaceAll(' ', '_')}_${combat.combatants.length + 1}',
      name: name,
      maxHp: hp,
      armorClass: ac,
      attackBonus: atk,
      damage: dice,
      damageType: damageType,
      initiativeBonus: init,
      // Os Ecos do mundo embutido: vulneráveis a fogo, imunes a psíquico.
      immune:
          s.world.id == 'cinzas_de_velmora' && _plain(name).startsWith('eco')
          ? {'psiquico'}
          : {},
      vulnerable:
          s.world.id == 'cinzas_de_velmora' && _plain(name).startsWith('eco')
          ? {'fogo'}
          : {},
    );
    combat.combatants.add(enemy);
    if (started) {
      combat.rollInitiative(_roller, s.character);
      s.combat = combat;
      final up = s.character.recordSkillUse('iniciativa');
      cards.add('Combate iniciado. Iniciativa: ${combat.playerInitiative}');
      if (up != null) {
        cards.add('Treino: Iniciativa sobe para ${signed(up.newValue)}');
      }
    } else {
      enemy.initiative = _roller.rollDie(20) + enemy.initiativeBonus;
    }
    cards.add('Entra no combate: ${enemy.name}');
    cards.add('Ordem: ${combat.order().join(' → ')}');
    return cards;
  }

  List<String> _damage(RpgState s, ToolCall c) {
    final roll = _roller.rollText(c.arg(0));
    final type = c.arg(1).isEmpty ? 'fisico' : _plain(c.arg(1));
    final damageType = s.world.damageTypes.contains(type) ? type : 'fisico';
    final ch = s.character;
    final o = ch.takeDamage(roll.total, damageType);
    if (o.ignored) return ['Você já está caído: o golpe comum não o atinge.'];
    final dr = ch.damageReductionFor(damageType);
    final cards = [
      'Dano: ${c.arg(0)} → ${roll.total} $damageType'
          '${dr > 0 ? ' (−$dr RD)' : ''} = ${o.dealt} · PV ${ch.hp}/${ch.maxHp}',
    ];
    if (o.becameDowned) {
      cards.add(
        o.devastating
            ? 'Você cai com 0 PV. Golpe devastador: a morte instantânea é '
                  'possível.'
            : 'Você cai com 0 PV.',
      );
    }
    return cards;
  }

  List<String> _heal(RpgState s, ToolCall c) {
    final roll = _roller.rollText(c.arg(0));
    final ch = s.character;
    final wasDowned = ch.status == CharacterStatus.downed;
    final healed = ch.heal(roll.total);
    return [
      'Cura: ${c.arg(0)} → $healed PV · PV ${ch.hp}/${ch.maxHp}',
      if (wasDowned && ch.status == CharacterStatus.active) 'Você se levanta.',
    ];
  }

  List<String> _xp(RpgState s, ToolCall c) {
    final amount = _int(c.arg(0), 'XP');
    final ch = s.character;
    final out = ch.grantXp(
      amount,
      onLevelUp: (character, level) => s.world.applyUnlocks(character, level),
    );
    final reason = c.arg(1);
    final cards = [
      '+${out.granted} XP${reason.isEmpty ? '' : ' — $reason'}'
          '${out.capped ? ' (limite por concessão)' : ''}',
    ];
    for (final up in out.levelUps) {
      cards.add('Nível ${up.level}! ${up.notes.join(', ')}');
    }
    if (ch.level < maxLevel) {
      cards.add('XP ${ch.xp}/${ch.xp + ch.xpToNextLevel}');
    }
    return cards;
  }

  int _qty(String raw) {
    if (raw.isEmpty) return 1;
    final q = _int(raw, 'Quantidade');
    if (q < 1 || q > 99) throw const RuleViolation('Quantidade de 1 a 99.');
    return q;
  }

  List<String> _addItem(RpgState s, ToolCall c) {
    final name = c.arg(0);
    if (name.isEmpty || name.length > 40) {
      throw const RuleViolation('Nome de item inválido.');
    }
    final q = _qty(c.arg(1));
    s.character.addItem(
      Item(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        quantity: q,
      ),
    );
    return ['Item: +$q $name'];
  }

  List<String> _removeItem(RpgState s, ToolCall c) {
    final q = _qty(c.arg(1));
    if (!s.character.removeItem(c.arg(0), quantity: q)) {
      throw RuleViolation('"${c.arg(0)}" não está no inventário.');
    }
    return ['Item: −$q ${c.arg(0)}'];
  }

  List<String> _equip(RpgState s, ToolCall c) {
    final item = s.character.equip(c.arg(0));
    return ['Equipado: ${item.name}'];
  }

  List<String> _rest(RpgState s, ToolCall c) {
    if (s.combat != null) {
      throw const RuleViolation('Não se descansa em combate.');
    }
    final long = _plain(c.arg(0)).startsWith('long');
    final ch = s.character;
    ch.rest(long: long);
    return [
      'Descanso ${long ? 'longo' : 'curto'}: ${ch.hp}/${ch.maxHp} PV, '
          '${ch.mp}/${ch.maxMp} PM',
    ];
  }

  List<String> _endCombat(RpgState s, ToolCall c) {
    if (s.combat == null) {
      throw const RuleViolation('Não há combate em andamento.');
    }
    s.combat = null;
    final why = c.arg(0);
    return ['Combate encerrado${why.isEmpty ? '' : ': $why'}.'];
  }

  List<String> _declare(RpgState s, ToolCall c) {
    final target = _target(s, c, 0);
    final state = switch (_plain(c.arg(1))) {
      final v when v.startsWith('incap') => CombatantState.incapacitated,
      final v when v.startsWith('desist') => CombatantState.surrendered,
      final v when v.startsWith('fug') => CombatantState.fled,
      _ => throw const RuleViolation('Estado: incapaz, desistente ou fugiu.'),
    };
    target.declare(state);
    return ['${target.name}: ${target.state.label}'];
  }

  List<String> _resolveDowned(RpgState s, ToolCall c) {
    if (c.arg(1).isEmpty) throw const RuleViolation('Diga o motivo.');
    final how = _plain(c.arg(0)).startsWith('rec')
        ? DownedResolution.recover
        : DownedResolution.killed;
    s.character.resolveDowned(how);
    if (how != DownedResolution.recover) s.combat = null;
    return [
      how == DownedResolution.recover
          ? 'Você se recupera com 1 PV — ${c.arg(1)}'
          : 'Você morreu — ${c.arg(1)}',
    ];
  }

  List<String> _improve(RpgState s, ToolCall c) {
    final skill = findSkill(c.arg(0));
    if (skill == null) {
      throw RuleViolation('Perícia inexistente: "${c.arg(0)}".');
    }
    if (c.arg(2).isEmpty) throw const RuleViolation('Diga o motivo.');
    final delta = _int(c.arg(1), 'Mudança');
    final v = s.character.improveSkill(skill.id, delta);
    return ['${skill.label} passa a ${signed(v)} — ${c.arg(2)}'];
  }
}
