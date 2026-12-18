import 'dart:math' as math;

import 'damage.dart';
import 'progression.dart';
import 'skills.dart';

/// Violação de uma regra do sistema (ação inválida). A mensagem é segura
/// para mostrar ao jogador ou devolver ao Mestre.
class RuleViolation implements Exception {
  const RuleViolation(this.message);
  final String message;

  @override
  String toString() => message;
}

enum CharacterStatus {
  active('Ativo'),
  downed('Caído'),
  dead('Morto');

  const CharacterStatus(this.label);
  final String label;
}

enum ItemBulk { tiny, small, medium, large, huge }

/// 7 espaços de equipamento + acessórios (sem limite).
enum EquipSlot {
  head('Cabeça'),
  torso('Torso'),
  arms('Braços'),
  legs('Pernas'),
  feet('Pés'),
  rightHand('Mão direita'),
  leftHand('Mão esquerda'),
  accessory('Acessório');

  const EquipSlot(this.label);
  final String label;
}

/// Teto de bônus de PV/PM máximos que uma fonte pode dar.
int maxHpBonusPerSource(int level) => 3 + level;
int maxMpBonusPerSource(int level) => 1 + level;

/// Teto de dano de uma arma ou habilidade nova.
int damageCapForLevel(int level) => 10 + 2 * level;

class Item {
  Item({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.bulk = ItemBulk.small,
    this.slot,
    this.damageDice,
    this.attackSkill,
    this.damageType = 'fisico',
    this.acBonus = 0,
    Map<String, int>? drBonus,
    this.maxHpBonus = 0,
    this.maxMpBonus = 0,
    this.note,
  }) : drBonus = drBonus ?? {};

  final String id;
  String name;
  int quantity;
  ItemBulk bulk;

  /// Espaço em que o item pode ser equipado (nulo = só inventário).
  EquipSlot? slot;
  String? damageDice;
  String? attackSkill;
  String damageType;
  int acBonus;
  Map<String, int> drBonus;
  int maxHpBonus;
  int maxMpBonus;
  String? note;

  bool get isWeapon => damageDice != null;

  Item copyWith({int? quantity}) => Item(
    id: id,
    name: name,
    quantity: quantity ?? this.quantity,
    bulk: bulk,
    slot: slot,
    damageDice: damageDice,
    attackSkill: attackSkill,
    damageType: damageType,
    acBonus: acBonus,
    drBonus: Map.of(drBonus),
    maxHpBonus: maxHpBonus,
    maxMpBonus: maxMpBonus,
    note: note,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'bulk': bulk.name,
    'slot': slot?.name,
    'damageDice': damageDice,
    'attackSkill': attackSkill,
    'damageType': damageType,
    'acBonus': acBonus,
    'drBonus': drBonus,
    'maxHpBonus': maxHpBonus,
    'maxMpBonus': maxMpBonus,
    'note': note,
  };

  factory Item.fromJson(Map<String, Object?> j) => Item(
    id: j['id'] as String,
    name: j['name'] as String,
    quantity: (j['quantity'] as num?)?.toInt() ?? 1,
    bulk: ItemBulk.values.firstWhere(
      (b) => b.name == j['bulk'],
      orElse: () => ItemBulk.small,
    ),
    slot: j['slot'] == null
        ? null
        : EquipSlot.values.firstWhere(
            (s) => s.name == j['slot'],
            orElse: () => EquipSlot.accessory,
          ),
    damageDice: j['damageDice'] as String?,
    attackSkill: j['attackSkill'] as String?,
    damageType: (j['damageType'] as String?) ?? 'fisico',
    acBonus: (j['acBonus'] as num?)?.toInt() ?? 0,
    drBonus: {
      for (final e in ((j['drBonus'] as Map?) ?? {}).entries)
        e.key as String: (e.value as num).toInt(),
    },
    maxHpBonus: (j['maxHpBonus'] as num?)?.toInt() ?? 0,
    maxMpBonus: (j['maxMpBonus'] as num?)?.toInt() ?? 0,
    note: j['note'] as String?,
  );
}

enum AbilityType {
  magic('Magia'),
  technique('Técnica de combate'),
  passive('Passiva'),
  active('Ativa'),
  ritual('Ritual'),
  power('Poder especial'),
  other('Outra');

  const AbilityType(this.label);
  final String label;
}

class Ability {
  Ability({
    required this.id,
    required this.name,
    required this.type,
    this.pmCost = 0,
    this.cooldown = 0,
    this.cooldownLeft = 0,
    this.skillId,
    this.damageDice,
    this.damageType = 'fisico',
    this.maxHpBonus = 0,
    this.maxMpBonus = 0,
    this.origin = '',
    this.effect = '',
  });

  final String id;
  final String name;
  final AbilityType type;
  final int pmCost;

  /// Recarga em turnos; cai 1 a cada turno do jogador.
  final int cooldown;
  int cooldownLeft;
  final String? skillId;
  final String? damageDice;
  final String damageType;

  /// Só passivas dão bônus de PV/PM máximos.
  final int maxHpBonus;
  final int maxMpBonus;
  final String origin;
  final String effect;

  bool get isPassive => type == AbilityType.passive;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'pmCost': pmCost,
    'cooldown': cooldown,
    'cooldownLeft': cooldownLeft,
    'skillId': skillId,
    'damageDice': damageDice,
    'damageType': damageType,
    'maxHpBonus': maxHpBonus,
    'maxMpBonus': maxMpBonus,
    'origin': origin,
    'effect': effect,
  };

  factory Ability.fromJson(Map<String, Object?> j) => Ability(
    id: j['id'] as String,
    name: j['name'] as String,
    type: AbilityType.values.firstWhere(
      (t) => t.name == j['type'],
      orElse: () => AbilityType.other,
    ),
    pmCost: (j['pmCost'] as num?)?.toInt() ?? 0,
    cooldown: (j['cooldown'] as num?)?.toInt() ?? 0,
    cooldownLeft: (j['cooldownLeft'] as num?)?.toInt() ?? 0,
    skillId: j['skillId'] as String?,
    damageDice: j['damageDice'] as String?,
    damageType: (j['damageType'] as String?) ?? 'fisico',
    maxHpBonus: (j['maxHpBonus'] as num?)?.toInt() ?? 0,
    maxMpBonus: (j['maxMpBonus'] as num?)?.toInt() ?? 0,
    origin: (j['origin'] as String?) ?? '',
    effect: (j['effect'] as String?) ?? '',
  );
}

/// Bônus específico a um assunto, concedido pelo Mestre com origem.
class Proficiency {
  Proficiency({
    required this.name,
    required this.bonus,
    this.skillId,
    this.origin = '',
    this.advantage = false,
    this.hidden = false,
  });

  final String name;
  int bonus;
  final String? skillId;
  final String origin;
  final bool advantage;

  /// Vantagem invisível: vale na rolagem, mas o cartão não mostra.
  final bool hidden;

  Map<String, Object?> toJson() => {
    'name': name,
    'bonus': bonus,
    'skillId': skillId,
    'origin': origin,
    'advantage': advantage,
    'hidden': hidden,
  };

  factory Proficiency.fromJson(Map<String, Object?> j) => Proficiency(
    name: j['name'] as String,
    bonus: (j['bonus'] as num?)?.toInt() ?? 0,
    skillId: j['skillId'] as String?,
    origin: (j['origin'] as String?) ?? '',
    advantage: (j['advantage'] as bool?) ?? false,
    hidden: (j['hidden'] as bool?) ?? false,
  );
}

class SkillState {
  SkillState({this.value = 0, this.uses = 0, this.trainings = 0});

  int value;

  /// Usos acumulados no ciclo atual (rumo à próxima melhora).
  int uses;

  /// Quantas vezes a perícia já subiu por treino.
  int trainings;

  Map<String, Object?> toJson() => {
    'v': value,
    'u': uses,
    't': trainings,
  };

  factory SkillState.fromJson(Map<String, Object?> j) => SkillState(
    value: (j['v'] as num?)?.toInt() ?? 0,
    uses: (j['u'] as num?)?.toInt() ?? 0,
    trainings: (j['t'] as num?)?.toInt() ?? 0,
  );
}

class DamageOutcome {
  const DamageOutcome({
    required this.raw,
    required this.dealt,
    required this.hpBefore,
    required this.hpAfter,
    this.becameDowned = false,
    this.devastating = false,
    this.ignored = false,
  });

  final int raw;
  final int dealt;
  final int hpBefore;
  final int hpAfter;
  final bool becameDowned;
  final bool devastating;

  /// O alvo já estava caído ou morto: o golpe comum não o atinge de novo.
  final bool ignored;
}

class SkillTraining {
  const SkillTraining(this.skillId, this.newValue, this.nextUses);
  final String skillId;
  final int newValue;

  /// Usos exigidos para a melhora seguinte.
  final int nextUses;
}

class LevelUp {
  const LevelUp(this.level, this.notes);
  final int level;
  final List<String> notes;
}

class XpOutcome {
  const XpOutcome({
    required this.requested,
    required this.granted,
    required this.levelUps,
  });

  final int requested;
  final int granted;
  final List<LevelUp> levelUps;
  bool get capped => granted < requested;
}

enum DownedResolution { recover, killed, bleedOut }

/// Personagem do jogador. Mutável; quem altera é o motor, a cada turno, e o
/// app salva o resultado.
class Character {
  Character({
    required this.name,
    required this.classId,
    required this.className,
    required this.hpStart,
    required this.hpPerLevel,
    required this.mpStart,
    required this.mpPerLevel,
    this.baseAc = 10,
    this.appearance = '',
    this.background = '',
    this.level = 1,
    int? xp,
    this.status = CharacterStatus.active,
    int? hp,
    int? mp,
    Map<String, SkillState>? skills,
    List<Proficiency>? proficiencies,
    List<Ability>? abilities,
    Map<EquipSlot, Item>? equipment,
    List<Item>? accessories,
    List<Item>? inventory,
    List<String>? history,
    Map<String, int>? baseDr,
    this.levelAcBonus = 0,
    this.turn = 0,
    this.xpBase = defaultXpBase,
    this.xpExponent = defaultXpExponent,
    this.portraitImageId,
  }) : xp = xp ?? 0,
       skills = skills ?? {for (final s in skillDefs) s.id: SkillState()},
       proficiencies = proficiencies ?? [],
       abilities = abilities ?? [],
       equipment = equipment ?? {},
       accessories = accessories ?? [],
       inventory = inventory ?? [],
       history = history ?? [],
       baseDr = baseDr ?? {} {
    // Os parâmetros `hp`/`mp` escondem os campos: atribui por `this`.
    this.hp = hp ?? maxHp;
    this.mp = mp ?? maxMp;
  }

  String name;
  final String classId;
  final String className;
  String appearance;
  String background;
  int level;
  int xp;
  CharacterStatus status;
  late int hp;
  late int mp;

  final int hpStart;
  final int hpPerLevel;
  final int mpStart;
  final int mpPerLevel;
  final int baseAc;
  int levelAcBonus;
  final double xpBase;
  final double xpExponent;
  int turn;

  /// Imagem (da galeria da campanha) usada como foto da ficha.
  String? portraitImageId;

  final Map<String, SkillState> skills;
  final List<Proficiency> proficiencies;
  final List<Ability> abilities;
  final Map<EquipSlot, Item> equipment;
  final List<Item> accessories;
  final List<Item> inventory;
  final List<String> history;
  final Map<String, int> baseDr;

  /// Perícias já usadas neste turno (no máximo 1 uso por perícia por turno).
  final Set<String> _usedThisTurn = {};

  // ---- Derivados ----

  Iterable<Item> get equippedItems => [...equipment.values, ...accessories];

  int _cap(int value, int cap) => math.min(value, cap);

  int get maxHp {
    var bonus = 0;
    for (final i in equippedItems) {
      bonus += _cap(i.maxHpBonus, maxHpBonusPerSource(level));
    }
    for (final a in abilities) {
      if (a.isPassive) bonus += _cap(a.maxHpBonus, maxHpBonusPerSource(level));
    }
    return math.max(1, hpStart + hpPerLevel * (level - 1) + bonus);
  }

  int get maxMp {
    var bonus = 0;
    for (final i in equippedItems) {
      bonus += _cap(i.maxMpBonus, maxMpBonusPerSource(level));
    }
    for (final a in abilities) {
      if (a.isPassive) bonus += _cap(a.maxMpBonus, maxMpBonusPerSource(level));
    }
    return math.max(0, mpStart + mpPerLevel * (level - 1) + bonus);
  }

  int get armorClass =>
      baseAc + levelAcBonus + equippedItems.fold<int>(0, (a, i) => a + i.acBonus);

  int damageReductionFor(String type) {
    var rd = baseDr[type] ?? 0;
    for (final i in equippedItems) {
      rd += i.drBonus[type] ?? 0;
    }
    return math.max(0, rd);
  }

  Map<String, int> get damageReductions {
    final types = <String>{...baseDr.keys};
    for (final i in equippedItems) {
      types.addAll(i.drBonus.keys);
    }
    return {
      for (final t in types)
        if (damageReductionFor(t) > 0) t: damageReductionFor(t),
    };
  }

  int get xpToNextLevel => level >= maxLevel
      ? 0
      : xpForLevel(level + 1, base: xpBase, exponent: xpExponent) - xp;

  int skillValue(String id) => skills[id]?.value ?? 0;

  /// Arma principal: mão direita se for arma, senão a esquerda.
  Item? get mainWeapon {
    final right = equipment[EquipSlot.rightHand];
    if (right != null && right.isWeapon) return right;
    final left = equipment[EquipSlot.leftHand];
    if (left != null && left.isWeapon) return left;
    return null;
  }

  /// Proficiência aplicável a [skillId] (a de maior bônus; só uma por
  /// rolagem). Sem [skillId], considera só as que valem para qualquer perícia.
  Proficiency? proficiencyFor(String skillId, {String? name}) {
    Proficiency? best;
    for (final p in proficiencies) {
      if (name != null && p.name.toLowerCase() != name.toLowerCase()) continue;
      if (p.skillId != null && p.skillId != skillId) continue;
      if (best == null || p.bonus > best.bonus) best = p;
    }
    return best;
  }

  // ---- Turno e treino ----

  /// Início de um turno do jogador: contador, recargas e usos de perícia.
  void startTurn() {
    turn++;
    _usedThisTurn.clear();
    for (final a in abilities) {
      if (a.cooldownLeft > 0) a.cooldownLeft--;
    }
  }

  /// Conta 1 uso da perícia (acerto ou erro). No máximo 1 por turno; ao
  /// juntar os usos exigidos a perícia sobe +1 (até +15).
  SkillTraining? recordSkillUse(String skillId) {
    final state = skills[skillId];
    if (state == null || state.value >= maxSkillValue) return null;
    if (!_usedThisTurn.add(skillId)) return null;
    state.uses++;
    final needed = usesForNextImprovement(skillId, state.trainings);
    if (state.uses < needed) return null;
    state.value++;
    state.trainings++;
    state.uses = 0;
    return SkillTraining(
      skillId,
      state.value,
      usesForNextImprovement(skillId, state.trainings),
    );
  }

  /// Mudança por acontecimento marcante (±1, entre −5 e +15). Não conta no
  /// custo do treino.
  int improveSkill(String skillId, int delta) {
    final state = skills[skillId];
    if (state == null) throw RuleViolation('Perícia inexistente: $skillId');
    if (delta != 1 && delta != -1) {
      throw const RuleViolation('A mudança de perícia é de 1 em 1.');
    }
    state.value = (state.value + delta).clamp(minSkillValue, maxSkillValue);
    return state.value;
  }

  // ---- Vida, dano e cura ----

  DamageOutcome takeDamage(
    int rawDamage,
    String type, {
    bool immune = false,
    bool vulnerable = false,
  }) {
    if (status != CharacterStatus.active) {
      return DamageOutcome(
        raw: rawDamage,
        dealt: 0,
        hpBefore: hp,
        hpAfter: hp,
        ignored: true,
      );
    }
    final dealt = damageAfterReduction(
      rawDamage,
      damageReduction: damageReductionFor(type),
      immune: immune,
      vulnerable: vulnerable,
    );
    final before = hp;
    hp = math.max(0, hp - dealt);
    final downed = before > 0 && hp == 0;
    if (downed) status = CharacterStatus.downed;
    return DamageOutcome(
      raw: rawDamage,
      dealt: dealt,
      hpBefore: before,
      hpAfter: hp,
      becameDowned: downed,
      devastating: downed &&
          isDevastatingBlow(damageDealt: dealt, hpBefore: before, maxHp: maxHp),
    );
  }

  /// Cura [amount] PV. Cura que leve a PV > 0 levanta o personagem caído.
  int heal(int amount) {
    if (status == CharacterStatus.dead || amount <= 0) return 0;
    final before = hp;
    hp = math.min(maxHp, hp + amount);
    if (status == CharacterStatus.downed && hp > 0) {
      status = CharacterStatus.active;
    }
    return hp - before;
  }

  int restoreMana(int amount) {
    if (status == CharacterStatus.dead || amount <= 0) return 0;
    final before = mp;
    mp = math.min(maxMp, mp + amount);
    return mp - before;
  }

  /// Destino do personagem caído (exige motivo, a cargo de quem chama).
  void resolveDowned(DownedResolution how) {
    if (status != CharacterStatus.downed) {
      throw const RuleViolation('O personagem não está caído.');
    }
    switch (how) {
      case DownedResolution.recover:
        hp = 1;
        status = CharacterStatus.active;
      case DownedResolution.killed || DownedResolution.bleedOut:
        status = CharacterStatus.dead;
    }
  }

  /// Descanso (só fora de combate e com o personagem em pé).
  void rest({required bool long}) {
    if (status != CharacterStatus.active) {
      throw const RuleViolation('Só é possível descansar em pé.');
    }
    if (long) {
      hp = maxHp;
      mp = maxMp;
      for (final a in abilities) {
        a.cooldownLeft = 0;
      }
    } else {
      hp = math.min(maxHp, hp + (maxHp + 1) ~/ 2);
      mp = math.min(maxMp, mp + (maxMp + 1) ~/ 2);
    }
  }

  /// Gasta PM e aciona a recarga. Lança [RuleViolation] se não puder usar.
  Ability useAbility(String nameOrId) {
    final key = nameOrId.trim().toLowerCase();
    final ability = abilities.cast<Ability?>().firstWhere(
      (a) => a!.id.toLowerCase() == key || a.name.toLowerCase() == key,
      orElse: () => null,
    );
    if (ability == null) {
      throw RuleViolation('O personagem não tem a habilidade "$nameOrId".');
    }
    if (status != CharacterStatus.active) {
      throw const RuleViolation('Caído ou morto não usa habilidades.');
    }
    if (ability.isPassive) {
      throw RuleViolation('${ability.name} é passiva e não se ativa.');
    }
    if (ability.cooldownLeft > 0) {
      throw RuleViolation(
        '${ability.name} recarrega em ${ability.cooldownLeft} turno(s).',
      );
    }
    if (mp < ability.pmCost) {
      throw RuleViolation('PM insuficiente para ${ability.name}.');
    }
    mp -= ability.pmCost;
    ability.cooldownLeft = ability.cooldown;
    return ability;
  }

  // ---- XP e nível ----

  /// Concede XP, limitada a 50% do trecho do nível atual ao seguinte.
  /// [unlocksFor] devolve o que a classe libera ao chegar em cada nível.
  XpOutcome grantXp(
    int amount, {
    LevelUpHook? onLevelUp,
  }) {
    if (status == CharacterStatus.dead || amount <= 0 || level >= maxLevel) {
      return XpOutcome(requested: amount, granted: 0, levelUps: const []);
    }
    final cap = maxXpPerGrant(level, base: xpBase, exponent: xpExponent);
    final granted = math.min(amount, cap);
    xp += granted;
    final ups = <LevelUp>[];
    while (level < maxLevel &&
        xp >= xpForLevel(level + 1, base: xpBase, exponent: xpExponent)) {
      level++;
      final notes = <String>[
        if (hpPerLevel > 0) '+$hpPerLevel PV máximos',
        if (mpPerLevel > 0) '+$mpPerLevel PM máximos',
      ];
      hp = math.min(maxHp, hp + hpPerLevel);
      mp = math.min(maxMp, mp + mpPerLevel);
      if (onLevelUp != null) notes.addAll(onLevelUp(this, level));
      history.add('Chegou ao nível $level (turno $turn).');
      ups.add(LevelUp(level, notes));
    }
    return XpOutcome(requested: amount, granted: granted, levelUps: ups);
  }

  // ---- Itens ----

  /// Adiciona ao inventário (soma a quantidade se o nome já existir e o
  /// item for simples).
  Item addItem(Item item) {
    for (final i in inventory) {
      if (i.name.toLowerCase() == item.name.toLowerCase() &&
          i.slot == item.slot &&
          i.damageDice == item.damageDice) {
        i.quantity += item.quantity;
        return i;
      }
    }
    inventory.add(item);
    return item;
  }

  /// Remove [quantity] do inventário (não mexe no que está equipado).
  bool removeItem(String name, {int quantity = 1}) {
    final key = name.trim().toLowerCase();
    for (final i in inventory) {
      if (i.name.toLowerCase() == key) {
        i.quantity -= quantity;
        if (i.quantity <= 0) inventory.remove(i);
        return true;
      }
    }
    return false;
  }

  /// Equipa um item do inventário; o anterior do espaço volta ao inventário.
  Item equip(String name) {
    final key = name.trim().toLowerCase();
    final item = inventory.cast<Item?>().firstWhere(
      (i) => i!.name.toLowerCase() == key,
      orElse: () => null,
    );
    if (item == null) throw RuleViolation('"$name" não está no inventário.');
    final slot = item.slot;
    if (slot == null) throw RuleViolation('${item.name} não é equipável.');
    final one = item.copyWith(quantity: 1);
    item.quantity -= 1;
    if (item.quantity <= 0) inventory.remove(item);
    if (slot == EquipSlot.accessory) {
      accessories.add(one);
    } else {
      final old = equipment[slot];
      if (old != null) addItem(old);
      equipment[slot] = one;
    }
    _clampResources();
    return one;
  }

  Item unequip(String name) {
    final key = name.trim().toLowerCase();
    for (final e in equipment.entries) {
      if (e.value.name.toLowerCase() == key) {
        equipment.remove(e.key);
        addItem(e.value);
        _clampResources();
        return e.value;
      }
    }
    for (final a in accessories) {
      if (a.name.toLowerCase() == key) {
        accessories.remove(a);
        addItem(a);
        _clampResources();
        return a;
      }
    }
    throw RuleViolation('"$name" não está equipado.');
  }

  /// Ao perder um bônus, PV/PM atuais descem ao novo máximo (ao ganhar, o
  /// atual não sobe sozinho).
  void _clampResources() {
    hp = math.min(hp, maxHp);
    mp = math.min(mp, maxMp);
  }

  // ---- Persistência ----

  Map<String, Object?> toJson() => {
    'name': name,
    'classId': classId,
    'className': className,
    'appearance': appearance,
    'background': background,
    'level': level,
    'xp': xp,
    'status': status.name,
    'hp': hp,
    'mp': mp,
    'hpStart': hpStart,
    'hpPerLevel': hpPerLevel,
    'mpStart': mpStart,
    'mpPerLevel': mpPerLevel,
    'baseAc': baseAc,
    'levelAcBonus': levelAcBonus,
    'xpBase': xpBase,
    'xpExponent': xpExponent,
    'turn': turn,
    'portraitImageId': portraitImageId,
    'skills': {for (final e in skills.entries) e.key: e.value.toJson()},
    'proficiencies': [for (final p in proficiencies) p.toJson()],
    'abilities': [for (final a in abilities) a.toJson()],
    'equipment': {
      for (final e in equipment.entries) e.key.name: e.value.toJson(),
    },
    'accessories': [for (final a in accessories) a.toJson()],
    'inventory': [for (final i in inventory) i.toJson()],
    'history': history,
    'baseDr': baseDr,
  };

  factory Character.fromJson(Map<String, Object?> j) {
    Map<String, Object?> asMap(Object? v) =>
        (v as Map).cast<String, Object?>();
    final skills = {for (final s in skillDefs) s.id: SkillState()};
    for (final e in ((j['skills'] as Map?) ?? {}).entries) {
      if (isSkillId(e.key as String)) {
        skills[e.key as String] = SkillState.fromJson(asMap(e.value));
      }
    }
    return Character(
      name: j['name'] as String,
      classId: j['classId'] as String,
      className: j['className'] as String,
      hpStart: (j['hpStart'] as num).toInt(),
      hpPerLevel: (j['hpPerLevel'] as num).toInt(),
      mpStart: (j['mpStart'] as num).toInt(),
      mpPerLevel: (j['mpPerLevel'] as num).toInt(),
      baseAc: (j['baseAc'] as num?)?.toInt() ?? 10,
      appearance: (j['appearance'] as String?) ?? '',
      background: (j['background'] as String?) ?? '',
      level: (j['level'] as num?)?.toInt() ?? 1,
      xp: (j['xp'] as num?)?.toInt() ?? 0,
      status: CharacterStatus.values.firstWhere(
        (s) => s.name == j['status'],
        orElse: () => CharacterStatus.active,
      ),
      skills: skills,
      proficiencies: [
        for (final p in (j['proficiencies'] as List?) ?? [])
          Proficiency.fromJson(asMap(p)),
      ],
      abilities: [
        for (final a in (j['abilities'] as List?) ?? [])
          Ability.fromJson(asMap(a)),
      ],
      equipment: {
        for (final e in ((j['equipment'] as Map?) ?? {}).entries)
          EquipSlot.values.firstWhere((s) => s.name == e.key):
              Item.fromJson(asMap(e.value)),
      },
      accessories: [
        for (final a in (j['accessories'] as List?) ?? [])
          Item.fromJson(asMap(a)),
      ],
      inventory: [
        for (final i in (j['inventory'] as List?) ?? [])
          Item.fromJson(asMap(i)),
      ],
      history: [for (final h in (j['history'] as List?) ?? []) h as String],
      baseDr: {
        for (final e in ((j['baseDr'] as Map?) ?? {}).entries)
          e.key as String: (e.value as num).toInt(),
      },
      levelAcBonus: (j['levelAcBonus'] as num?)?.toInt() ?? 0,
      turn: (j['turn'] as num?)?.toInt() ?? 0,
      xpBase: (j['xpBase'] as num?)?.toDouble() ?? defaultXpBase,
      xpExponent: (j['xpExponent'] as num?)?.toDouble() ?? defaultXpExponent,
      portraitImageId: j['portraitImageId'] as String?,
      // Os valores atuais vêm depois do construtor (que parte do máximo).
    )
      ..hp = (j['hp'] as num?)?.toInt() ?? 0
      ..mp = (j['mp'] as num?)?.toInt() ?? 0;
  }
}

/// Chamado a cada nível ganho para aplicar os desbloqueios da classe;
/// devolve as notas a mostrar ao jogador.
typedef LevelUpHook = List<String> Function(Character character, int level);
