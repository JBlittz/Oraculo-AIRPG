import 'character.dart';
import 'progression.dart';
import 'skills.dart';

/// Desbloqueio de uma classe ao chegar em certo nível.
class ClassUnlock {
  const ClassUnlock(
    this.level, {
    this.skillBonuses = const {},
    this.ability,
    this.acBonus = 0,
    this.damageReduction = const {},
    this.note,
  });

  final int level;
  final Map<String, int> skillBonuses;
  final Ability Function()? ability;
  final int acBonus;
  final Map<String, int> damageReduction;
  final String? note;
}

/// Classe jogável. PV/PM e habilidade base vêm do documento do sistema; os
/// valores de perícia, o equipamento e os desbloqueios por nível são
/// definições do app (o documento só fixa as regras de validação).
class CharacterClass {
  const CharacterClass({
    required this.id,
    required this.name,
    required this.summary,
    required this.hpStart,
    required this.mpStart,
    required this.hpPerLevel,
    required this.mpPerLevel,
    required this.startingSkills,
    required this.baseAbility,
    required this.startingItems,
    this.unlocks = const [],
  });

  final String id;
  final String name;
  final String summary;
  final int hpStart;
  final int mpStart;
  final int hpPerLevel;
  final int mpPerLevel;

  /// Valores diferentes de zero; as demais perícias começam em 0.
  final Map<String, int> startingSkills;
  final Ability Function() baseAbility;
  final List<Item> Function() startingItems;
  final List<ClassUnlock> unlocks;
}

/// Problemas de um conjunto de perícias iniciais, pela regra do sistema.
/// Lista vazia = válido.
List<String> validateStartingSkills(Map<String, int> values) {
  final problems = <String>[];
  final full = {for (final s in skillDefs) s.id: values[s.id] ?? 0};
  for (final id in values.keys) {
    if (!isSkillId(id)) problems.add('Perícia inexistente: $id.');
  }
  for (final e in full.entries) {
    if (e.value < minStartingSkill || e.value > maxStartingSkill) {
      problems.add(
        '${e.key}: valor ${e.value} fora de $minStartingSkill a '
        '+$maxStartingSkill.',
      );
    }
  }
  final nonZero = full.values.where((v) => v != 0).toList();
  if (nonZero.length < 12) {
    problems.add('Pelo menos 12 das 24 perícias devem ser diferentes de zero.');
  }
  if (full.values.where((v) => v < 0).length < 3) {
    problems.add('Pelo menos 3 perícias devem ser negativas.');
  }
  if (!full.values.any((v) => v >= 2)) {
    problems.add('Pelo menos uma perícia deve se destacar (+2 ou mais).');
  }
  final ones = nonZero.where((v) => v == 1 || v == -1).length;
  if (nonZero.isNotEmpty && ones * 2 <= nonZero.length) {
    problems.add('A maioria dos valores diferentes de zero deve ser −1 ou +1.');
  }
  final counts = <int, int>{};
  for (final v in full.values) {
    counts[v] = (counts[v] ?? 0) + 1;
  }
  final zeros = counts[0] ?? 0;
  if (zeros > 12) problems.add('O zero não pode passar de metade da lista.');
  final topOther = counts.entries
      .where((e) => e.key != 0)
      .fold<int>(0, (m, e) => e.value > m ? e.value : m);
  if (zeros < topOther) {
    problems.add('O zero deve ser o valor mais comum.');
  }
  return problems;
}

class WorldDefinition {
  const WorldDefinition({
    required this.id,
    required this.name,
    required this.premise,
    required this.rules,
    required this.damageTypes,
    required this.startLocation,
    required this.places,
    required this.factions,
    required this.npcs,
    required this.mainQuest,
    required this.milestones,
    required this.classes,
    this.xpBase = defaultXpBase,
    this.xpExponent = defaultXpExponent,
  });

  final String id;
  final String name;
  final String premise;
  final List<String> rules;
  final List<String> damageTypes;
  final String startLocation;
  final List<String> places;
  final List<String> factions;
  final List<String> npcs;
  final String mainQuest;
  final List<String> milestones;
  final List<CharacterClass> classes;
  final double xpBase;
  final double xpExponent;

  CharacterClass? classById(String id) {
    for (final c in classes) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Resumo do mundo para o prompt do Mestre (curto, por causa do contexto).
  String promptSummary() =>
      '''
MUNDO: $name. $premise
Regras do universo: ${rules.join(' ')}
Tipos de dano: ${damageTypes.join(', ')}.
Locais: ${places.join('; ')}.
Facções: ${factions.join(', ')}.
Personagens com segredos: ${npcs.join(', ')}.
Linha principal "$mainQuest" (referência, não trilho): ${milestones.join(', ')}.
Início: $startLocation.''';

  /// Cria o personagem inicial de [cls] (nível 1, equipado).
  Character createCharacter({
    required CharacterClass cls,
    required String name,
    String appearance = '',
    String background = '',
  }) {
    final c = Character(
      name: name,
      classId: cls.id,
      className: cls.name,
      hpStart: cls.hpStart,
      hpPerLevel: cls.hpPerLevel,
      mpStart: cls.mpStart,
      mpPerLevel: cls.mpPerLevel,
      appearance: appearance,
      background: background,
      xpBase: xpBase,
      xpExponent: xpExponent,
    );
    cls.startingSkills.forEach((id, v) => c.skills[id]!.value = v);
    c.abilities.add(cls.baseAbility());
    c.hp = c.maxHp;
    c.mp = c.maxMp;
    for (final item in cls.startingItems()) {
      c.addItem(item);
      if (item.slot != null) {
        try {
          c.equip(item.name);
        } on RuleViolation {
          // Fica no inventário.
        }
      }
    }
    c.hp = c.maxHp;
    c.mp = c.maxMp;
    return c;
  }

  /// Aplica os desbloqueios da classe do nível [level]; devolve as notas.
  List<String> applyUnlocks(Character c, int level) {
    final cls = classById(c.classId);
    if (cls == null) return const [];
    final notes = <String>[];
    for (final u in cls.unlocks.where((u) => u.level == level)) {
      u.skillBonuses.forEach((id, bonus) {
        final s = c.skills[id];
        if (s == null) return;
        s.value = (s.value + bonus).clamp(minSkillValue, maxSkillValue);
        notes.add('${skillsById[id]!.label} +$bonus');
      });
      final make = u.ability;
      if (make != null) {
        final a = make();
        c.abilities.add(a);
        notes.add('Nova habilidade: ${a.name}');
      }
      if (u.acBonus != 0) {
        c.levelAcBonus += u.acBonus;
        notes.add('CA +${u.acBonus}');
      }
      u.damageReduction.forEach((type, v) {
        c.baseDr[type] = (c.baseDr[type] ?? 0) + v;
        notes.add('RD $type +$v');
      });
      if (u.note != null) notes.add(u.note!);
    }
    return notes;
  }
}

Item _item(
  String id,
  String name, {
  EquipSlot? slot,
  ItemBulk bulk = ItemBulk.small,
  String? dice,
  String? skill,
  String type = 'fisico',
  int ac = 0,
  int quantity = 1,
}) => Item(
  id: id,
  name: name,
  slot: slot,
  bulk: bulk,
  damageDice: dice,
  attackSkill: skill,
  damageType: type,
  acBonus: ac,
  quantity: quantity,
);

Ability _ability(
  String id,
  String name,
  AbilityType type, {
  int pm = 0,
  int cooldown = 0,
  String? skill,
  String? dice,
  String dmgType = 'fisico',
  int hpBonus = 0,
  String effect = '',
}) => Ability(
  id: id,
  name: name,
  type: type,
  pmCost: pm,
  cooldown: cooldown,
  skillId: skill,
  damageDice: dice,
  damageType: dmgType,
  maxHpBonus: hpBonus,
  origin: 'Classe',
  effect: effect,
);

final CharacterClass juramentado = CharacterClass(
  id: 'juramentado',
  name: 'Juramentado da Vigília',
  summary: 'Guerreiro resistente, treinado para proteger.',
  hpStart: 16,
  mpStart: 2,
  hpPerLevel: 3,
  mpPerLevel: 0,
  startingSkills: const {
    'luta': 3, 'atletismo': 2, 'furtividade': -2, 'ladinagem': -1,
    'vigor': 2, 'iniciativa': 1, 'percepcao': 1, 'vontade': 2,
    'persuasao': 1, 'enganacao': -2, 'intimidacao': 1, 'empatia': 1,
    'arcanismo': -1, 'fe': 1, 'ocultismo': -1,
  },
  baseAbility: () => _ability(
    'juramento_firme',
    'Juramento Firme',
    AbilityType.passive,
    hpBonus: 2,
    effect: 'A palavra dada o mantém de pé: +2 PV máximos.',
  ),
  startingItems: () => [
    _item('espada', 'Espada da Vigília',
        slot: EquipSlot.rightHand, dice: '1d6', skill: 'luta'),
    _item('escudo', 'Escudo de ferro', slot: EquipSlot.leftHand, ac: 1),
    _item('cota', 'Cota de couro reforçado',
        slot: EquipSlot.torso, ac: 1, bulk: ItemBulk.medium),
    _item('racao', 'Ração de viagem', bulk: ItemBulk.tiny, quantity: 2),
  ],
  unlocks: [
    const ClassUnlock(2, skillBonuses: {'vigor': 1}),
    ClassUnlock(3, ability: () => _ability(
      'golpe_de_escudo', 'Golpe de Escudo', AbilityType.technique,
      pm: 1, cooldown: 2, skill: 'luta', dice: '1d4',
      effect: 'Golpeia com o escudo e abre a guarda do alvo.',
    )),
    const ClassUnlock(5, skillBonuses: {'vontade': 1}),
    const ClassUnlock(6, damageReduction: {'fisico': 1}),
    const ClassUnlock(8, skillBonuses: {'atletismo': 1}),
    const ClassUnlock(10, acBonus: 1),
  ],
);

final CharacterClass cinzamante = CharacterClass(
  id: 'cinzamante',
  name: 'Cinzamante',
  summary: 'Conjurador que lê a memória dos mortos nas cinzas.',
  hpStart: 9,
  mpStart: 10,
  hpPerLevel: 1,
  mpPerLevel: 2,
  startingSkills: const {
    'luta': -1, 'atletismo': -2, 'furtividade': 1, 'vigor': -1,
    'percepcao': 1, 'investigacao': 1, 'conhecimento': 2, 'vontade': 2,
    'empatia': 1, 'arcanismo': 2, 'canalizacao': 4, 'ocultismo': 2,
    'sensibilidade': 1,
  },
  baseAbility: () => _ability(
    'lamina_de_cinza',
    'Lâmina de Cinza',
    AbilityType.magic,
    pm: 1,
    cooldown: 1,
    skill: 'canalizacao',
    dice: '1d8',
    dmgType: 'cinza',
    effect: 'Molda cinzas numa lâmina que corta à distância curta.',
  ),
  startingItems: () => [
    _item('cajado', 'Cajado de cinzeiro',
        slot: EquipSlot.rightHand, dice: '1d6', skill: 'luta'),
    _item('manto', 'Manto cinzento', slot: EquipSlot.torso, ac: 1),
    _item('bolsa_cinzas', 'Bolsa de cinzas', bulk: ItemBulk.tiny, quantity: 3),
  ],
  unlocks: [
    const ClassUnlock(2, skillBonuses: {'arcanismo': 1}),
    ClassUnlock(3, ability: () => _ability(
      'ler_cinzas', 'Ler Cinzas', AbilityType.ritual,
      pm: 2, cooldown: 3, skill: 'ocultismo',
      effect: 'Lê a memória deixada nas cinzas (teste de Vontade se for de um morto).',
    )),
    const ClassUnlock(4, skillBonuses: {'canalizacao': 1}),
    ClassUnlock(6, ability: () => _ability(
      'cinza_cortante', 'Cinza Cortante', AbilityType.magic,
      pm: 3, cooldown: 3, skill: 'canalizacao', dice: '2d6', dmgType: 'cinza',
      effect: 'Uma rajada de cinzas afiadas.',
    )),
    const ClassUnlock(8, skillBonuses: {'vontade': 1}),
    const ClassUnlock(10, acBonus: 1),
  ],
);

final CharacterClass rastreador = CharacterClass(
  id: 'rastreador',
  name: 'Rastreador',
  summary: 'Arqueiro e sobrevivente das florestas.',
  hpStart: 12,
  mpStart: 4,
  hpPerLevel: 2,
  mpPerLevel: 1,
  startingSkills: const {
    'mira': 4, 'atletismo': 1, 'acrobacia': 1, 'furtividade': 2, 'vigor': 1,
    'iniciativa': 1, 'percepcao': 3, 'medicina': 1, 'sobrevivencia': 3,
    'persuasao': -1, 'enganacao': -1, 'atuacao': -2, 'arcanismo': -1,
    'sensibilidade': 1,
  },
  baseAbility: () => _ability(
    'tiro_mirado',
    'Tiro Mirado',
    AbilityType.technique,
    pm: 1,
    cooldown: 1,
    skill: 'mira',
    dice: '1d4',
    effect: 'Respira fundo e mira num ponto fraco.',
  ),
  startingItems: () => [
    _item('arco', 'Arco curto',
        slot: EquipSlot.rightHand, dice: '1d6', skill: 'mira'),
    _item('casaco', 'Casaco de caça', slot: EquipSlot.torso, ac: 1),
    _item('flechas', 'Flechas', bulk: ItemBulk.tiny, quantity: 20),
  ],
  unlocks: [
    const ClassUnlock(2, skillBonuses: {'sobrevivencia': 1}),
    ClassUnlock(3, ability: () => _ability(
      'armadilha_rapida', 'Armadilha Rápida', AbilityType.technique,
      pm: 1, cooldown: 3, skill: 'ladinagem',
      effect: 'Monta uma armadilha simples com o que há por perto.',
    )),
    const ClassUnlock(5, skillBonuses: {'mira': 1}),
    const ClassUnlock(6, skillBonuses: {'percepcao': 1}),
    const ClassUnlock(8, skillBonuses: {'furtividade': 1}),
    const ClassUnlock(10, acBonus: 1),
  ],
);

final CharacterClass andarilho = CharacterClass(
  id: 'andarilho',
  name: 'Andarilho de Becos',
  summary: 'Ladino ágil, de mãos rápidas e língua afiada.',
  hpStart: 11,
  mpStart: 4,
  hpPerLevel: 2,
  mpPerLevel: 1,
  startingSkills: const {
    'luta': 1, 'mira': 1, 'acrobacia': 3, 'furtividade': 4, 'ladinagem': 3,
    'iniciativa': 1, 'percepcao': 2, 'investigacao': 1, 'vontade': -1,
    'enganacao': 3, 'intimidacao': -1, 'empatia': 1, 'atuacao': 1, 'fe': -2,
  },
  baseAbility: () => _ability(
    'golpe_traicoeiro',
    'Golpe Traiçoeiro',
    AbilityType.technique,
    pm: 1,
    cooldown: 2,
    skill: 'luta',
    dice: '1d4',
    effect: 'Ataca quando o alvo está distraído.',
  ),
  startingItems: () => [
    _item('adaga', 'Adaga', slot: EquipSlot.rightHand, dice: '1d6', skill: 'luta'),
    _item('casaco_beco', 'Casaco escuro', slot: EquipSlot.torso, ac: 1),
    _item('gazuas', 'Gazuas', bulk: ItemBulk.tiny),
  ],
  unlocks: [
    const ClassUnlock(2, skillBonuses: {'ladinagem': 1}),
    ClassUnlock(3, ability: () => _ability(
      'passo_de_sombra', 'Passo de Sombra', AbilityType.technique,
      pm: 1, cooldown: 3, skill: 'furtividade',
      effect: 'Some na penumbra e reaparece em outro ponto próximo.',
    )),
    const ClassUnlock(5, skillBonuses: {'enganacao': 1}),
    const ClassUnlock(7, skillBonuses: {'acrobacia': 1}),
    const ClassUnlock(9, skillBonuses: {'percepcao': 1}),
    const ClassUnlock(10, acBonus: 1),
  ],
);

/// Mundo embutido (fonte: seção 10 de `contexto-sistema-chat.md`).
final WorldDefinition cinzasDeVelmora = WorldDefinition(
  id: 'cinzas_de_velmora',
  name: 'Cinzas de Velmora',
  premise:
      'Há vinte anos o Sol Rubro se apagou por uma noite; desde então cai '
      'uma chuva fina de cinzas sobre o reino. As cinzas guardam memórias '
      'dos mortos. Fantasia sombria de baixa magia.',
  rules: [
    'Cinzamancia exige cinzas reais.',
    'Ler a memória de um morto exige teste de Vontade; falhar causa dano psíquico.',
    'Não há mortos-vivos: os Ecos são memórias com forma, vulneráveis a fogo e imunes a dano psíquico.',
    'Ninguém ressuscita.',
  ],
  damageTypes: ['fisico', 'fogo', 'gelo', 'psiquico', 'cinza'],
  startLocation: 'Taverna do Lampião Torto, em Brasa Baixa, ao anoitecer',
  places: [
    'Brasa Baixa (porto e contrabando: Taverna do Lampião Torto, Cais das Correntes, Capela da Vigília)',
    'Floresta Cinérea (Clareira dos Sinos)',
    'Altaneira (capital: Torre das Lâmpadas)',
    'Fossos de Ormen (minas ao norte)',
  ],
  factions: [
    'Ordem da Vigília',
    'Conselho das Sete Lâmpadas',
    'Irmandade da Cinza',
    'Os Sem-Lume',
  ],
  npcs: [
    'Mestra Iolanda Vess',
    'Capitão Rurik Dahl',
    'Nell Corvo',
    'Conselheira Aurelia Marn',
  ],
  mainQuest: 'O Rei nas Cinzas',
  milestones: [
    'selo real',
    'memória do mensageiro',
    'traição na Vigília',
    'expedição Marn',
    'fossos',
    'destino da coroa',
  ],
  classes: [juramentado, cinzamante, rastreador, andarilho],
);

/// Mundos embutidos.
final List<WorldDefinition> builtInWorlds = [cinzasDeVelmora];

WorldDefinition? worldById(String? id) {
  for (final w in builtInWorlds) {
    if (w.id == id) return w;
  }
  return null;
}
