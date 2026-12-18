import 'dart:math';

import 'package:airpg/engine/character.dart';
import 'package:airpg/engine/checks.dart';
import 'package:airpg/engine/combat.dart';
import 'package:airpg/engine/damage.dart';
import 'package:airpg/engine/dice.dart';
import 'package:airpg/engine/progression.dart';
import 'package:airpg/engine/skills.dart';
import 'package:airpg/engine/world.dart';
import 'package:flutter_test/flutter_test.dart';

class _Scripted implements Random {
  _Scripted(this.values);
  final List<int> values;
  int _i = 0;
  @override
  int nextInt(int max) => values[_i++] - 1;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

DiceRoller _roller(List<int> v) => DiceRoller(_Scripted(v));

Character _hero([CharacterClass? cls]) => cinzasDeVelmora.createCharacter(
  cls: cls ?? juramentado,
  name: 'Teste',
);

void main() {
  group('perícias', () {
    test('são 24, com ids únicos e 4 grupos', () {
      expect(skillDefs.length, 24);
      expect(skillsById.length, 24);
      expect(SkillGroup.values.length, 4);
    });

    test('busca ignora acento e caixa', () {
      expect(findSkill('Percepção')?.id, 'percepcao');
      expect(findSkill('  CANALIZAÇÃO ')?.id, 'canalizacao');
      expect(findSkill('fé')?.id, 'fe');
      expect(findSkill('xyz'), isNull);
    });

    test('usos da 1ª melhora seguem a tabela do sistema', () {
      expect(skillsById['ocultismo']!.baseUses, 2);
      expect(skillsById['conhecimento']!.baseUses, 3);
      expect(skillsById['furtividade']!.baseUses, 4);
      expect(skillsById['mira']!.baseUses, 5);
      expect(skillsById['luta']!.baseUses, 6);
    });
  });

  group('XP e nível', () {
    test('curva padrão confere com a tabela de referência', () {
      expect(xpForLevel(1), 0);
      expect(xpForLevel(2), 100);
      expect(xpForLevel(3), 303);
      expect(xpForLevel(5), 919);
      expect(xpForLevel(10), 3363);
      expect(xpForLevel(50), 50619);
      expect(xpForLevel(100), 155961);
    });

    test('nível a partir da XP', () {
      expect(levelForXp(0), 1);
      expect(levelForXp(99), 1);
      expect(levelForXp(100), 2);
      expect(levelForXp(302), 2);
      expect(levelForXp(303), 3);
      expect(levelForXp(1000000), 100);
    });

    test('concessão máxima = 50% do trecho, mínimo 1', () {
      expect(maxXpPerGrant(1), 50);
      expect(maxXpPerGrant(2), 101); // (303 − 100) / 2, para baixo
      expect(maxXpPerGrant(100), 0);
    });

    test('treino por uso cresce 50% arredondado para cima', () {
      expect(
        [for (var i = 0; i < 6; i++) usesForNextImprovement('ocultismo', i)],
        [2, 3, 5, 8, 12, 18],
      );
      expect(usesForNextImprovement('luta', 0), 6);
      expect(usesForNextImprovement('luta', 1), 9);
      expect(usesForNextImprovement('inexistente', 0), 4);
    });
  });

  group('classes e mundo', () {
    test('perícias iniciais de todas as classes seguem a regra', () {
      for (final c in cinzasDeVelmora.classes) {
        expect(validateStartingSkills(c.startingSkills), isEmpty, reason: c.id);
      }
    });

    test('o validador reprova conjuntos fora da regra', () {
      expect(validateStartingSkills({'luta': 5}), isNotEmpty);
      expect(validateStartingSkills({}), isNotEmpty);
      expect(validateStartingSkills({'inexistente': 1}), isNotEmpty);
    });

    test('PV/PM iniciais e ganho por nível conferem com o documento', () {
      expect(
        [for (final c in cinzasDeVelmora.classes)
          (c.id, c.hpStart, c.mpStart, c.hpPerLevel, c.mpPerLevel)],
        [
          ('juramentado', 16, 2, 3, 0),
          ('cinzamante', 9, 10, 1, 2),
          ('rastreador', 12, 4, 2, 1),
          ('andarilho', 11, 4, 2, 1),
        ],
      );
    });

    test('personagem novo: equipado, recursos cheios, 24 perícias', () {
      final c = _hero();
      expect(c.level, 1);
      expect(c.skills.length, 24);
      expect(c.skillValue('luta'), 3);
      expect(c.skillValue('mira'), 0);
      // 16 base + 2 do passivo Juramento Firme.
      expect(c.maxHp, 18);
      expect(c.hp, 18);
      expect(c.maxMp, 2);
      // 10 + escudo 1 + cota 1.
      expect(c.armorClass, 12);
      expect(c.mainWeapon?.name, 'Espada da Vigília');
      expect(c.abilities.single.isPassive, isTrue);
    });

    test('Cinzamante começa com a Lâmina de Cinza e PM cheio', () {
      final c = _hero(cinzamante);
      expect(c.maxMp, 10);
      expect(c.abilities.single.name, 'Lâmina de Cinza');
      expect(c.mp, 10);
    });

    test('sobe de nível aplicando ganhos e desbloqueios da classe', () {
      final c = _hero();
      final out = c.grantXp(
        50,
        onLevelUp: (ch, lvl) => cinzasDeVelmora.applyUnlocks(ch, lvl),
      );
      expect(out.granted, 50);
      expect(c.level, 1);
      final second = c.grantXp(
        50,
        onLevelUp: (ch, lvl) => cinzasDeVelmora.applyUnlocks(ch, lvl),
      );
      expect(second.levelUps.single.level, 2);
      expect(c.level, 2);
      expect(c.maxHp, 18 + 3);
      expect(c.skillValue('vigor'), 3); // desbloqueio do nível 2: +1
      expect(c.history.last, contains('nível 2'));
    });

    test('XP por concessão é limitada', () {
      final c = _hero();
      final out = c.grantXp(5000);
      expect(out.granted, 50);
      expect(out.capped, isTrue);
      expect(c.xp, 50);
    });
  });

  group('treino por uso', () {
    test('1 uso por perícia por turno; sobe ao juntar os usos', () {
      final c = _hero(cinzamante);
      c.startTurn();
      // Ocultismo: 2 usos para a 1ª melhora.
      expect(c.recordSkillUse('ocultismo'), isNull);
      expect(c.recordSkillUse('ocultismo'), isNull); // mesmo turno: não conta
      expect(c.skills['ocultismo']!.uses, 1);
      c.startTurn();
      final up = c.recordSkillUse('ocultismo');
      expect(up, isNotNull);
      expect(up!.newValue, 3);
      expect(up.nextUses, 3);
      expect(c.skills['ocultismo']!.uses, 0);
      expect(c.skills['ocultismo']!.trainings, 1);
    });

    test('para em +15 e improve_skill respeita −5..+15', () {
      final c = _hero();
      c.skills['luta']!.value = 15;
      c.startTurn();
      expect(c.recordSkillUse('luta'), isNull);
      expect(c.improveSkill('luta', 1), 15);
      c.skills['furtividade']!.value = -5;
      expect(c.improveSkill('furtividade', -1), -5);
      expect(() => c.improveSkill('luta', 2), throwsA(isA<RuleViolation>()));
    });
  });

  group('dano e recursos', () {
    test('bruto ≤ 0 não causa dano; vulnerabilidade antes da RD', () {
      expect(damageAfterReduction(0), 0);
      expect(damageAfterReduction(-3), 0);
      expect(damageAfterReduction(5, damageReduction: 2, vulnerable: true), 8);
      expect(damageAfterReduction(3, damageReduction: 10), 1);
      expect(damageAfterReduction(50, immune: true), 0);
    });

    test('golpe devastador: excedente ≥ 50% dos PV máximos', () {
      expect(isDevastatingBlow(damageDealt: 20, hpBefore: 5, maxHp: 20), isTrue);
      expect(isDevastatingBlow(damageDealt: 14, hpBefore: 5, maxHp: 20), isFalse);
      expect(isDevastatingBlow(damageDealt: 3, hpBefore: 5, maxHp: 20), isFalse);
    });

    test('0 PV deixa caído, sem morte automática; cura levanta', () {
      final c = _hero();
      final o = c.takeDamage(30, 'fisico');
      expect(c.hp, 0);
      expect(c.status, CharacterStatus.downed);
      expect(o.becameDowned, isTrue);
      expect(o.devastating, isTrue); // sobraram 12 de 18 PV máximos
      // Golpe comum não atinge de novo um caído.
      expect(c.takeDamage(5, 'fisico').ignored, isTrue);
      expect(c.hp, 0);
      expect(() => c.useAbility('Juramento Firme'), throwsA(isA<RuleViolation>()));
      expect(() => c.rest(long: false), throwsA(isA<RuleViolation>()));
      expect(c.heal(4), 4);
      expect(c.status, CharacterStatus.active);
    });

    test('destino do caído: recuperar (1 PV) ou morrer', () {
      final a = _hero()..takeDamage(99, 'fisico');
      a.resolveDowned(DownedResolution.recover);
      expect((a.hp, a.status), (1, CharacterStatus.active));
      final b = _hero()..takeDamage(99, 'fisico');
      b.resolveDowned(DownedResolution.killed);
      expect(b.status, CharacterStatus.dead);
      expect(() => _hero().resolveDowned(DownedResolution.killed),
          throwsA(isA<RuleViolation>()));
    });

    test('RD do item reduz o dano do tipo, com piso 1', () {
      final c = _hero()..baseDr['fisico'] = 2;
      final o = c.takeDamage(5, 'fisico');
      expect(o.dealt, 3);
      expect(c.takeDamage(1, 'fisico').dealt, 1);
    });

    test('descanso curto recupera ceil(max/2); longo recupera tudo', () {
      final c = _hero(cinzamante)
        ..takeDamage(8, 'fisico')
        ..mp = 0;
      c.rest(long: false);
      expect(c.mp, 5);
      expect(c.hp, 6); // 1 PV + ceil(9/2)
      c.rest(long: true);
      expect(c.hp, c.maxHp);
      expect(c.mp, c.maxMp);
    });

    test('habilidade gasta PM e entra em recarga', () {
      final c = _hero(cinzamante);
      final a = c.useAbility('Lâmina de Cinza');
      expect(a.name, 'Lâmina de Cinza');
      expect(c.mp, 9);
      expect(() => c.useAbility('lamina_de_cinza'),
          throwsA(isA<RuleViolation>())); // em recarga
      c.startTurn();
      expect(c.useAbility('lamina_de_cinza').cooldownLeft, 1);
      expect(() => c.useAbility('Nada'), throwsA(isA<RuleViolation>()));
    });

    test('equipar troca o item do espaço e o anterior volta ao inventário', () {
      final c = _hero();
      c.addItem(Item(
        id: 'm',
        name: 'Maça',
        slot: EquipSlot.rightHand,
        damageDice: '1d8',
        attackSkill: 'luta',
      ));
      c.equip('Maça');
      expect(c.mainWeapon?.name, 'Maça');
      expect(c.inventory.any((i) => i.name == 'Espada da Vigília'), isTrue);
      c.unequip('Maça');
      expect(c.mainWeapon, isNull);
      expect(() => c.equip('Ração de viagem'), throwsA(isA<RuleViolation>()));
    });

    test('bônus de PV de item perdido derruba o atual ao novo máximo', () {
      final c = _hero();
      c.addItem(Item(id: 'a', name: 'Amuleto', slot: EquipSlot.accessory, maxHpBonus: 3));
      c.equip('Amuleto');
      expect(c.maxHp, 21);
      expect(c.hp, 18); // ao ganhar, o atual não sobe sozinho
      c.heal(10);
      expect(c.hp, 21);
      c.unequip('Amuleto');
      expect(c.hp, 18);
    });

    test('teto de bônus de PV por fonte é 3 + nível', () {
      final c = _hero();
      c.addItem(Item(id: 'a', name: 'Relíquia', slot: EquipSlot.accessory, maxHpBonus: 50));
      c.equip('Relíquia');
      expect(c.maxHp, 18 + 4);
    });

    test('JSON preserva o personagem', () {
      final c = _hero(rastreador)
        ..takeDamage(3, 'fisico')
        ..grantXp(20)
        ..history.add('Nada.');
      final again = Character.fromJson(c.toJson());
      expect(again.toJson(), c.toJson());
      expect(again.hp, c.hp);
      expect(again.mainWeapon?.name, 'Arco curto');
    });
  });

  group('desvantagem', () {
    test('vale o menor d20 e guarda o descartado', () {
      final t = rollD20Test(
        _roller([17, 6]),
        modifier: 2,
        target: 10,
        mode: RollMode.disadvantage,
      );
      expect(t.natural, 6);
      expect(t.discarded, 17);
      expect(t.success, isFalse);
    });

    test('vantagem vale o maior', () {
      final t = rollD20Test(_roller([6, 17]), modifier: 0, target: 10, advantage: true);
      expect((t.natural, t.discarded), (17, 6));
    });
  });

  group('combate', () {
    Combat fight() => Combat(
      startedAtTurn: 3,
      combatants: [
        Combatant(
          id: 'eco',
          name: 'Eco',
          maxHp: 20,
          armorClass: 12,
          attackBonus: 3,
          damage: DiceExpression.parse('1d6'),
          damageType: 'psiquico',
          initiativeBonus: 1,
          immune: {'psiquico'},
          vulnerable: {'fogo'},
        ),
        Combatant(
          id: 'lobo',
          name: 'Lobo',
          maxHp: 8,
          armorClass: 11,
          attackBonus: 2,
          damage: DiceExpression.parse('1d4'),
        ),
      ],
    );

    test('estados por PV: ferido ≤ 50%, crítico ≤ 25%, morto em 0', () {
      final eco = fight().combatants.first;
      expect(eco.state, CombatantState.healthy);
      eco.hp = 10;
      expect(eco.state, CombatantState.wounded);
      eco.hp = 5;
      expect(eco.state, CombatantState.critical);
      eco.hp = 0;
      expect(eco.state, CombatantState.dead);
      expect(eco.targetable, isFalse);
    });

    test('Mestre só declara Incapaz, Desistente ou Fugiu', () {
      final eco = fight().combatants.first;
      expect(() => eco.declare(CombatantState.wounded),
          throwsA(isA<RuleViolation>()));
      eco.declare(CombatantState.surrendered);
      expect(eco.state, CombatantState.surrendered);
      expect(eco.targetable, isTrue); // desistente ainda pode ser atacado
      eco.declare(CombatantState.fled);
      expect(eco.targetable, isFalse);
    });

    test('0 PV vira Incapaz (nocaute) quando declarado', () {
      final lobo = fight().combatants.last..declare(CombatantState.incapacitated);
      lobo.hp = 0;
      expect(lobo.state, CombatantState.incapacitated);
    });

    test('iniciativa: maior primeiro; empate, jogador antes', () {
      final c = fight();
      final player = _hero()..skills['iniciativa']!.value = 1;
      // jogador d20=9 +1 = 10; eco d20=9 +1 = 10; lobo d20=3 +0 = 3
      c.rollInitiative(_roller([9, 9, 3]), player);
      expect(c.order(), ['Jogador', 'Eco', 'Lobo']);
      c.adjustInitiative(c.combatants.last, 5); // Lobo 3 → 8
      c.adjustInitiative(c.combatants.first, -5); // Eco 10 → 5
      expect(c.order(), ['Jogador', 'Lobo', 'Eco']);
      expect(() => c.adjustInitiative(c.combatants.first, 0),
          throwsA(isA<RuleViolation>()));
      expect(() => c.adjustInitiative(c.combatants.first, 6),
          throwsA(isA<RuleViolation>()));
    });

    test('rodada = turno atual − turno de início (mínimo 1)', () {
      final c = fight();
      expect(c.round(3), 1);
      expect(c.round(7), 4);
    });

    test('ataque do jogador usa a arma principal; vulnerabilidade a fogo dobra', () {
      final c = fight();
      final p = _hero(); // luta +3; espada 1d6
      // d20=15 (+3 = 18 ≥ 12) acerta; dano 1d6 = 4.
      final r = c.playerAttack(_roller([15, 4]), p, c.combatants.first);
      expect(r.attack.hit, isTrue);
      expect(r.dealt, 4);
      expect(c.combatants.first.hp, 16);
    });

    test('imunidade a psíquico zera o dano; RD do jogador não zera o dano', () {
      final c = fight();
      expect(c.combatants.first.takeDamage(9, 'psiquico'), 0);
      expect(c.combatants.first.takeDamage(4, 'fogo'), 8);
    });

    test('ataque do inimigo contra a CA do jogador; golpe derruba', () {
      final c = fight();
      final p = _hero(); // CA 12
      p.hp = 2;
      // d20=10 +3 = 13 ≥ 12 acerta; dano 1d6 = 5 → 2 PV vão a 0.
      final r = c.enemyAttack(_roller([10, 5]), c.combatants.first, p);
      expect(r.attack.hit, isTrue);
      expect(r.outcome!.becameDowned, isTrue);
      expect(p.status, CharacterStatus.downed);
    });

    test('JSON preserva o combate', () {
      final c = fight()..combatants.first.hp = 7;
      c.combatants.last.declare(CombatantState.fled);
      final again = Combat.fromJson(c.toJson());
      expect(again.toJson(), c.toJson());
      expect(again.combatants.first.state, CombatantState.wounded);
    });
  });
}
