import 'dart:math' as math;

import 'character.dart';
import 'checks.dart';
import 'damage.dart';
import 'dice.dart';

/// Limites de um combatente criado pelo Mestre.
const int maxEnemyHp = 2000;
const int minEnemyAc = 1;
const int maxEnemyAc = 40;
const int minAttackBonus = -5;
const int maxAttackBonus = 20;
const int minInitiativeBonus = -5;
const int maxInitiativeBonus = 10;
const int maxInitiativeAdjust = 5;

enum CombatantState {
  healthy('Saudável'),
  wounded('Ferido'),
  critical('Crítico'),
  dead('Morto'),
  incapacitated('Incapaz'),
  surrendered('Desistente'),
  fled('Fugiu');

  const CombatantState(this.label);
  final String label;
}

/// Estados que o Mestre pode declarar (os de PV são calculados).
const Set<CombatantState> narrativeStates = {
  CombatantState.incapacitated,
  CombatantState.surrendered,
  CombatantState.fled,
};

class Combatant {
  Combatant({
    required this.id,
    required this.name,
    required this.maxHp,
    required this.armorClass,
    required this.attackBonus,
    required this.damage,
    this.damageType = 'fisico',
    this.initiativeBonus = 0,
    this.ally = false,
    Map<String, int>? damageReduction,
    Set<String>? immune,
    Set<String>? vulnerable,
  }) : hp = maxHp,
       damageReduction = damageReduction ?? {},
       immune = immune ?? {},
       vulnerable = vulnerable ?? {};

  final String id;
  final String name;
  final int maxHp;
  int hp;
  final int armorClass;
  final int attackBonus;
  final DiceExpression damage;
  final String damageType;
  final int initiativeBonus;
  final bool ally;
  final Map<String, int> damageReduction;
  final Set<String> immune;
  final Set<String> vulnerable;
  int initiative = 0;
  CombatantState? declared;

  CombatantState get state {
    final d = declared;
    if (d == CombatantState.fled) return d!;
    if (hp <= 0) return d ?? CombatantState.dead;
    if (d != null) return d;
    if (hp * 4 <= maxHp) return CombatantState.critical;
    if (hp * 2 <= maxHp) return CombatantState.wounded;
    return CombatantState.healthy;
  }

  /// Morto e quem fugiu não podem ser atacados; o desistente ainda pode.
  bool get targetable =>
      state != CombatantState.dead && state != CombatantState.fled;

  /// Em condições de agir.
  bool get canAct =>
      state != CombatantState.dead &&
      state != CombatantState.fled &&
      state != CombatantState.incapacitated &&
      state != CombatantState.surrendered;

  /// Aplica dano já com imunidade, vulnerabilidade e RD do alvo.
  int takeDamage(int raw, String type) {
    final dealt = damageAfterReduction(
      raw,
      damageReduction: damageReduction[type] ?? 0,
      immune: immune.contains(type),
      vulnerable: vulnerable.contains(type),
    );
    hp = math.max(0, hp - dealt);
    return dealt;
  }

  /// Só agrava: nunca melhora Ferido/Crítico.
  void declare(CombatantState s) {
    if (!narrativeStates.contains(s)) {
      throw const RuleViolation(
        'O Mestre só pode declarar Incapaz, Desistente ou Fugiu.',
      );
    }
    declared = s;
  }
}

class PlayerAttackResult {
  const PlayerAttackResult({
    required this.attack,
    required this.target,
    required this.weaponName,
    required this.skillId,
    required this.modifier,
    this.dealt = 0,
  });

  final AttackResult attack;
  final Combatant target;
  final String weaponName;
  final String skillId;
  final int modifier;

  /// Dano efetivo após RD/imunidade (0 se errou).
  final int dealt;
}

class EnemyAttackResult {
  const EnemyAttackResult({required this.attacker, required this.attack, this.outcome});

  final Combatant attacker;
  final AttackResult attack;

  /// Nulo se errou.
  final DamageOutcome? outcome;
}

class Combat {
  Combat({required this.startedAtTurn, required this.combatants});

  final int startedAtTurn;
  final List<Combatant> combatants;
  int playerInitiative = 0;

  /// Rodada = turno atual − turno em que o combate começou (mínimo 1).
  int round(int currentTurn) => math.max(1, currentTurn - startedAtTurn);

  Iterable<Combatant> get enemies => combatants.where((c) => !c.ally);

  /// Ainda há inimigo em condições de lutar.
  bool get hasActiveEnemy => enemies.any((c) => c.canAct);

  Combatant? byName(String name) {
    final key = name.trim().toLowerCase();
    for (final c in combatants) {
      if (c.id.toLowerCase() == key || c.name.toLowerCase() == key) return c;
    }
    for (final c in combatants) {
      if (c.name.toLowerCase().contains(key) && key.isNotEmpty) return c;
    }
    return null;
  }

  /// Ordem de ação: maior iniciativa primeiro; empate: jogador, depois a
  /// ordem de entrada. O motor não bloqueia ação fora de ordem.
  List<String> order() {
    final entries = <({String name, int init, int index})>[
      (name: 'Jogador', init: playerInitiative, index: -1),
      for (var i = 0; i < combatants.length; i++)
        (name: combatants[i].name, init: combatants[i].initiative, index: i),
    ]..sort((a, b) {
        final byInit = b.init.compareTo(a.init);
        return byInit != 0 ? byInit : a.index.compareTo(b.index);
      });
    return [for (final e in entries) e.name];
  }

  /// Rola a iniciativa de todos (jogador: d20 + Iniciativa + circunstancial).
  void rollInitiative(
    DiceRoller roller,
    Character player, {
    int circumstantial = 0,
  }) {
    final mod = player.skillValue('iniciativa') +
        circumstantial.clamp(-maxCircumstantial, maxCircumstantial);
    playerInitiative = roller.rollDie(20) + mod;
    for (final c in combatants) {
      c.initiative = roller.rollDie(20) + c.initiativeBonus;
    }
  }

  /// Ajuste de iniciativa por interpretação: ±5 por vez, nunca 0.
  void adjustInitiative(Combatant c, int delta) {
    if (delta == 0 || delta.abs() > maxInitiativeAdjust) {
      throw const RuleViolation('O ajuste de iniciativa é de ±1 a ±5.');
    }
    c.initiative += delta;
  }

  PlayerAttackResult playerAttack(
    DiceRoller roller,
    Character player,
    Combatant target, {
    RollMode mode = RollMode.normal,
    int circumstantial = 0,
  }) {
    if (player.status != CharacterStatus.active) {
      throw const RuleViolation('Caído ou morto não ataca.');
    }
    if (!target.targetable) {
      throw RuleViolation('${target.name} não pode ser atacado.');
    }
    final weapon = player.mainWeapon;
    final skillId = weapon?.attackSkill ?? 'luta';
    final dice = DiceExpression.parse(weapon?.damageDice ?? '1d2');
    final prof = player.proficiencyFor(skillId);
    final modifier = player.skillValue(skillId) +
        (prof?.bonus ?? 0) +
        circumstantial.clamp(-maxCircumstantial, maxCircumstantial);
    final effectiveMode = mode == RollMode.normal && (prof?.advantage ?? false)
        ? RollMode.advantage
        : mode;
    final attack = rollAttack(
      roller,
      attackModifier: modifier,
      armorClass: target.armorClass,
      damage: dice,
      mode: effectiveMode,
    );
    var dealt = 0;
    if (attack.hit && attack.damage != null) {
      dealt = target.takeDamage(
        attack.damage!.total,
        weapon?.damageType ?? 'fisico',
      );
    }
    return PlayerAttackResult(
      attack: attack,
      target: target,
      weaponName: weapon?.name ?? 'Desarmado',
      skillId: skillId,
      modifier: modifier,
      dealt: dealt,
    );
  }

  EnemyAttackResult enemyAttack(
    DiceRoller roller,
    Combatant attacker,
    Character player,
  ) {
    if (!attacker.canAct) {
      throw RuleViolation('${attacker.name} não está em condições de agir.');
    }
    final attack = rollAttack(
      roller,
      attackModifier: attacker.attackBonus,
      armorClass: player.armorClass,
      damage: attacker.damage,
    );
    DamageOutcome? outcome;
    if (attack.hit && attack.damage != null) {
      outcome = player.takeDamage(attack.damage!.total, attacker.damageType);
    }
    return EnemyAttackResult(
      attacker: attacker,
      attack: attack,
      outcome: outcome,
    );
  }

  Map<String, Object?> toJson() => {
    'startedAtTurn': startedAtTurn,
    'playerInitiative': playerInitiative,
    'combatants': [
      for (final c in combatants)
        {
          'id': c.id,
          'name': c.name,
          'maxHp': c.maxHp,
          'hp': c.hp,
          'ac': c.armorClass,
          'atk': c.attackBonus,
          'dmg': c.damage.toString(),
          'dmgType': c.damageType,
          'initBonus': c.initiativeBonus,
          'init': c.initiative,
          'ally': c.ally,
          'dr': c.damageReduction,
          'immune': c.immune.toList(),
          'vuln': c.vulnerable.toList(),
          'declared': c.declared?.name,
        },
    ],
  };

  factory Combat.fromJson(Map<String, Object?> j) {
    final list = <Combatant>[];
    for (final raw in (j['combatants'] as List)) {
      final m = (raw as Map).cast<String, Object?>();
      final c = Combatant(
        id: m['id'] as String,
        name: m['name'] as String,
        maxHp: (m['maxHp'] as num).toInt(),
        armorClass: (m['ac'] as num).toInt(),
        attackBonus: (m['atk'] as num).toInt(),
        damage: DiceExpression.parse(m['dmg'] as String),
        damageType: (m['dmgType'] as String?) ?? 'fisico',
        initiativeBonus: (m['initBonus'] as num?)?.toInt() ?? 0,
        ally: (m['ally'] as bool?) ?? false,
        damageReduction: {
          for (final e in ((m['dr'] as Map?) ?? {}).entries)
            e.key as String: (e.value as num).toInt(),
        },
        immune: {for (final t in (m['immune'] as List?) ?? []) t as String},
        vulnerable: {for (final t in (m['vuln'] as List?) ?? []) t as String},
      )..hp = (m['hp'] as num).toInt()
        ..initiative = (m['init'] as num?)?.toInt() ?? 0;
      final declared = m['declared'] as String?;
      if (declared != null) {
        c.declared = CombatantState.values.firstWhere(
          (s) => s.name == declared,
          orElse: () => CombatantState.incapacitated,
        );
      }
      list.add(c);
    }
    return Combat(
      startedAtTurn: (j['startedAtTurn'] as num?)?.toInt() ?? 0,
      combatants: list,
    )..playerInitiative = (j['playerInitiative'] as num?)?.toInt() ?? 0;
  }
}
