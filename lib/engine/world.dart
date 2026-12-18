import 'character.dart';
import 'custom_class.dart';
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
    this.tagline = '',
    this.synopsis = '',
    this.tone = '',
    this.enemies = const [],
    this.classBeats = const {},
    this.classSuggestions = const [],
    this.xpBase = defaultXpBase,
    this.xpExponent = defaultXpExponent,
  });

  final String id;
  final String name;

  /// Frase curta na lista de mundos.
  final String tagline;

  /// Explicação do mundo para o jogador (sem spoilers), mostrada ao escolher.
  final String synopsis;

  /// Tom e ar da narração.
  final String tone;

  /// Inimigos e ameaças típicos.
  final List<String> enemies;

  /// Marcos da história que mudam conforme a classe (segredo do Mestre).
  final Map<String, List<String>> classBeats;

  /// Exemplos de classe para mundos sem classes prontas.
  final List<String> classSuggestions;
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

  /// Mundo com classes prontas? Senão a classe é criada a partir do texto do
  /// jogador.
  bool get hasClasses => classes.isNotEmpty;

  /// Resumo do mundo para o prompt do Mestre: lista de consulta, curta.
  String promptSummary() => [
    'MUNDO: $name. $premise',
    if (tone.isNotEmpty) 'Tom: $tone',
    if (rules.isNotEmpty) 'Regras do universo: ${rules.join(' ')}',
    if (damageTypes.isNotEmpty) 'Tipos de dano: ${damageTypes.join(', ')}.',
    if (places.isNotEmpty) 'Locais: ${places.join('; ')}.',
    if (factions.isNotEmpty) 'Facções: ${factions.join(', ')}.',
    if (enemies.isNotEmpty) 'Inimigos: ${enemies.join('; ')}.',
    if (npcs.isNotEmpty) 'Personagens com segredos: ${npcs.join(', ')}.',
    if (mainQuest.isNotEmpty)
      'Linha principal "$mainQuest" (referência, não trilho): '
          '${milestones.join(', ')}.',
    if (startLocation.isNotEmpty) 'Início: $startLocation.',
  ].join('\n');

  /// Marcos secretos da história para [classId] (vazio se não houver).
  List<String> beatsFor(String classId) => classBeats[classId] ?? const [];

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
    if (cls == null) return genericUnlocks(c, level);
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

Item makeItem(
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

Ability makeAbility(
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
    'luta': 3,
    'atletismo': 2,
    'furtividade': -2,
    'ladinagem': -1,
    'vigor': 2,
    'iniciativa': 1,
    'percepcao': 1,
    'vontade': 2,
    'persuasao': 1,
    'enganacao': -2,
    'intimidacao': 1,
    'empatia': 1,
    'arcanismo': -1,
    'fe': 1,
    'ocultismo': -1,
  },
  baseAbility: () => makeAbility(
    'juramento_firme',
    'Juramento Firme',
    AbilityType.passive,
    hpBonus: 2,
    effect: 'A palavra dada o mantém de pé: +2 PV máximos.',
  ),
  startingItems: () => [
    makeItem(
      'espada',
      'Espada da Vigília',
      slot: EquipSlot.rightHand,
      dice: '1d6',
      skill: 'luta',
    ),
    makeItem('escudo', 'Escudo de ferro', slot: EquipSlot.leftHand, ac: 1),
    makeItem(
      'cota',
      'Cota de couro reforçado',
      slot: EquipSlot.torso,
      ac: 1,
      bulk: ItemBulk.medium,
    ),
    makeItem('racao', 'Ração de viagem', bulk: ItemBulk.tiny, quantity: 2),
  ],
  unlocks: [
    const ClassUnlock(2, skillBonuses: {'vigor': 1}),
    ClassUnlock(
      3,
      ability: () => makeAbility(
        'golpe_de_escudo',
        'Golpe de Escudo',
        AbilityType.technique,
        pm: 1,
        cooldown: 2,
        skill: 'luta',
        dice: '1d4',
        effect: 'Golpeia com o escudo e abre a guarda do alvo.',
      ),
    ),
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
    'luta': -1,
    'atletismo': -2,
    'furtividade': 1,
    'vigor': -1,
    'percepcao': 1,
    'investigacao': 1,
    'conhecimento': 2,
    'vontade': 2,
    'empatia': 1,
    'arcanismo': 2,
    'canalizacao': 4,
    'ocultismo': 2,
    'sensibilidade': 1,
  },
  baseAbility: () => makeAbility(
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
    makeItem(
      'cajado',
      'Cajado de cinzeiro',
      slot: EquipSlot.rightHand,
      dice: '1d6',
      skill: 'luta',
    ),
    makeItem('manto', 'Manto cinzento', slot: EquipSlot.torso, ac: 1),
    makeItem(
      'bolsa_cinzas',
      'Bolsa de cinzas',
      bulk: ItemBulk.tiny,
      quantity: 3,
    ),
  ],
  unlocks: [
    const ClassUnlock(2, skillBonuses: {'arcanismo': 1}),
    ClassUnlock(
      3,
      ability: () => makeAbility(
        'ler_cinzas',
        'Ler Cinzas',
        AbilityType.ritual,
        pm: 2,
        cooldown: 3,
        skill: 'ocultismo',
        effect: 'Lê a memória deixada nas cinzas (teste de Vontade se for de um morto).',
      ),
    ),
    const ClassUnlock(4, skillBonuses: {'canalizacao': 1}),
    ClassUnlock(
      6,
      ability: () => makeAbility(
        'cinza_cortante',
        'Cinza Cortante',
        AbilityType.magic,
        pm: 3,
        cooldown: 3,
        skill: 'canalizacao',
        dice: '2d6',
        dmgType: 'cinza',
        effect: 'Uma rajada de cinzas afiadas.',
      ),
    ),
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
    'mira': 4,
    'atletismo': 1,
    'acrobacia': 1,
    'furtividade': 2,
    'vigor': 1,
    'iniciativa': 1,
    'percepcao': 3,
    'medicina': 1,
    'sobrevivencia': 3,
    'persuasao': -1,
    'enganacao': -1,
    'atuacao': -2,
    'arcanismo': -1,
    'sensibilidade': 1,
  },
  baseAbility: () => makeAbility(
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
    makeItem(
      'arco',
      'Arco curto',
      slot: EquipSlot.rightHand,
      dice: '1d6',
      skill: 'mira',
    ),
    makeItem('casaco', 'Casaco de caça', slot: EquipSlot.torso, ac: 1),
    makeItem('flechas', 'Flechas', bulk: ItemBulk.tiny, quantity: 20),
  ],
  unlocks: [
    const ClassUnlock(2, skillBonuses: {'sobrevivencia': 1}),
    ClassUnlock(
      3,
      ability: () => makeAbility(
        'armadilha_rapida',
        'Armadilha Rápida',
        AbilityType.technique,
        pm: 1,
        cooldown: 3,
        skill: 'ladinagem',
        effect: 'Monta uma armadilha simples com o que há por perto.',
      ),
    ),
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
    'luta': 1,
    'mira': 1,
    'acrobacia': 3,
    'furtividade': 4,
    'ladinagem': 3,
    'iniciativa': 1,
    'percepcao': 2,
    'investigacao': 1,
    'vontade': -1,
    'enganacao': 3,
    'intimidacao': -1,
    'empatia': 1,
    'atuacao': 1,
    'fe': -2,
  },
  baseAbility: () => makeAbility(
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
    makeItem(
      'adaga',
      'Adaga',
      slot: EquipSlot.rightHand,
      dice: '1d6',
      skill: 'luta',
    ),
    makeItem('casaco_beco', 'Casaco escuro', slot: EquipSlot.torso, ac: 1),
    makeItem('gazuas', 'Gazuas', bulk: ItemBulk.tiny),
  ],
  unlocks: [
    const ClassUnlock(2, skillBonuses: {'ladinagem': 1}),
    ClassUnlock(
      3,
      ability: () => makeAbility(
        'passo_de_sombra',
        'Passo de Sombra',
        AbilityType.technique,
        pm: 1,
        cooldown: 3,
        skill: 'furtividade',
        effect: 'Some na penumbra e reaparece em outro ponto próximo.',
      ),
    ),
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
  tagline: 'Fantasia sombria: um reino em cinzas e quatro caminhos.',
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
  synopsis:
      'Velmora é um reino de fantasia sombria e de pouca magia. Há vinte '
      'anos o Sol Rubro se apagou por uma noite e, desde então, uma chuva '
      'fina de cinzas cai sobre tudo. As cinzas guardam a memória dos mortos '
      'e quem aprende a lê-las ganha poder, mas paga por isso. Não há '
      'mortos-vivos nem ressurreição: os Ecos são memórias que ganharam '
      'forma. Um rei desaparecido, um selo roubado e quatro facções '
      'disputam a verdade. A história começa numa taverna do porto de Brasa '
      'Baixa, ao anoitecer.',
  tone: 'sombrio, melancólico, perda e lealdade contra verdade',
  enemies: [
    'Ecos (memórias com forma; vulneráveis a fogo, imunes a dano psíquico)',
    'saqueadores dos Sem-Lume',
    'soldados corrompidos da Vigília',
    'feras da Floresta Cinérea',
  ],
  classBeats: {
    'juramentado': [
      'Selo real: a Vigília jurou guardá-lo; Iolanda Vess cobra do jogador a recuperação como dever pessoal.',
      'Memória do mensageiro: o capitão Rurik Dahl pede que não seja lida; o que ela revela expõe a própria Ordem.',
      'Traição na Vigília: vem de dentro, de alguém que o ensinou; o juramento fica contra a verdade.',
      'Expedição Marn: a Ordem oferece escolta oficial, como prova de lealdade.',
      'Fossos: soldados da Vigília guardam as minas; obedecer ou desertar.',
      'Coroa: devolver, entregar à Ordem ou quebrar o juramento.',
    ],
    'cinzamante': [
      'Selo real: só quem lê cinzas enxerga seu rastro; a Irmandade da Cinza oferece ajuda com preço.',
      'Memória do mensageiro: só o jogador a lê sem a Irmandade; falhar custa dano psíquico e o Eco o reconhece.',
      'Traição na Vigília: vista primeiro nas cinzas, como memória de quem já morreu.',
      'Expedição Marn: Aurelia Marn precisa de um leitor de cinzas; sua oferta esconde um segundo motivo.',
      'Fossos: as cinzas mais antigas guardam a memória do rei.',
      'Coroa: cinzamancia e o custo de ler o próprio rei; poder contra consciência.',
    ],
    'rastreador': [
      'Selo real: pistas físicas levam à Floresta Cinérea e à Clareira dos Sinos.',
      'Memória do mensageiro: ele foi seguido; o jogador reconstrói a fuga por rastros antes de qualquer leitura.',
      'Traição na Vigília: rastros mostram quem saiu do posto naquela noite; Nell Corvo sabe mais do que diz.',
      'Expedição Marn: o jogador é o guia, e a rota é a moeda de troca.',
      'Fossos: rastrear sobreviventes e caça nas galerias.',
      'Coroa: seguir a trilha até o fim e decidir quem a encontra primeiro.',
    ],
    'andarilho': [
      'Selo real: passou pelo mercado negro de Brasa Baixa; os Sem-Lume são contatos úteis e perigosos.',
      'Memória do mensageiro: roubar ou vender a leitura; informação vale mais que força.',
      'Traição na Vigília: o jogador vê de fora e pode vender, chantagear ou revelar.',
      'Expedição Marn: entrar como ladrão, penetra ou aliado; cada papel muda o acesso.',
      'Fossos: contrabandistas conhecem túneis que a Vigília ignora.',
      'Coroa: negociar com todos os lados; ninguém confia em quem vende segredos.',
    ],
  },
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

/// Mundo embutido sem classes prontas: a classe nasce do texto do jogador.
final WorldDefinition ecosDeNeon = WorldDefinition(
  id: 'ecos_de_neon',
  name: 'Ecos de Neon',
  tagline: 'Cyberpunk adulto: Nova Kyoto, 2189, uma IA que sumiu.',
  synopsis:
      'Nova Kyoto, 2189: uma megacidade japonesa dominada por megacorporações, '
      'inteligências artificiais e crime organizado. Arranha-céus de luxo, '
      'favelas verticais e distritos subterrâneos dividem a cidade. Implantes '
      'cibernéticos são comuns, memórias são vendidas e a identidade humana '
      'está cada vez menos garantida. A Kitsune Corporation vigia tudo. Uma '
      'IA experimental sumiu dos servidores, pessoas perdem a memória e '
      'desaparecem, e uma mensagem de alguém que deveria estar morto oferece '
      'uma fortuna para encontrá-la. Sem caminho certo: as escolhas deixam '
      'marcas.',
  tone:
      'adulto, sombrio, moralmente ambíguo; conspiração, traição, violência, '
      'investigação e dilemas éticos',
  premise:
      'Nova Kyoto, 2189. Megacorporações, IAs e crime organizado controlam uma '
      'cidade vigiada pela Kitsune Corporation. Implantes são comuns e '
      'memórias são mercadoria.',
  rules: [
    'Implantes cibernéticos são comuns; memórias podem ser comercializadas.',
    'A Kitsune Corporation controla infraestrutura, segurança e redes neurais.',
    'Não há final predeterminado; decisões têm consequências duradouras.',
  ],
  damageTypes: ['fisico', 'fogo', 'eletrico', 'toxico', 'psiquico'],
  startLocation: 'Neon District, num bar de neon, de madrugada',
  places: [
    'Neon District (bares, cassinos, mercados clandestinos)',
    'The Undercity (cidade subterrânea de excluídos e criminosos)',
    'Kitsune Tower (sede da megacorporação)',
    'Black Market 09 (armas, implantes e memórias)',
    'Eden (distrito luxuoso das elites)',
  ],
  factions: [
    'Kitsune Corporation',
    'Ronins (mercenários cibernéticos caçadores de humanos)',
    'Black Lotus (crime organizado: memórias e órgãos artificiais)',
    'AMATERASU (IA de intenção desconhecida)',
  ],
  enemies: [
    'Ronins',
    'agentes de segurança da Kitsune',
    'capangas da Black Lotus',
    'drones e sistemas hostis',
  ],
  npcs: [
    'Yuki (hacker fugitiva que conhece os segredos da Kitsune)',
    'Raze (mercenário veterano de implantes militares e passado misterioso)',
    'Mika (médica clandestina de modificações cibernéticas)',
    'Ghost (IA de uma rede ilegal que troca informação por favores)',
  ],
  mainQuest: 'Ecos de Neon',
  milestones: [
    'mensagem cifrada',
    'rastro da AMATERASU',
    'perdas de memória',
    'Black Lotus e Kitsune',
    'projeto de consciência',
    'destino da cidade',
  ],
  classes: const [],
  classSuggestions: [
    'Mercenário cibernético',
    'Netrunner',
    'Médico clandestino',
    'Investigador de rua',
  ],
);

/// Campanha de mundo livre: o mundo vem do texto do jogador (documento
/// guardado na campanha), e o sistema de regras é o do app.
final WorldDefinition mundoLivre = WorldDefinition(
  id: 'livre',
  name: 'Aventura livre',
  premise: '',
  rules: const [],
  damageTypes: ['fisico', 'fogo', 'gelo', 'eletrico', 'toxico', 'psiquico'],
  startLocation: '',
  places: const [],
  factions: const [],
  npcs: const [],
  mainQuest: '',
  milestones: const [],
  classes: const [],
);

/// Mundos prontos que o jogador pode escolher.
final List<WorldDefinition> builtInWorlds = [cinzasDeVelmora, ecosDeNeon];

WorldDefinition? worldById(String? id) {
  if (id == mundoLivre.id) return mundoLivre;
  for (final w in builtInWorlds) {
    if (w.id == id) return w;
  }
  return null;
}
