import 'character.dart';
import 'dice.dart';
import 'skills.dart';
import 'world.dart';

/// Id usado por classes criadas a partir do texto do jogador.
const String customClassId = 'custom';

/// Faixas permitidas a uma classe (documento do sistema).
const int minClassHp = 8, maxClassHp = 20;
const int minHpPerLevel = 1, maxHpPerLevel = 3;
const int minClassMp = 0, maxClassMp = 12;
const int minMpPerLevel = 0, maxMpPerLevel = 3;

/// Resultado da leitura da ficha escrita pela IA.
class CustomClassResult {
  const CustomClassResult(this.cls, this.problems);

  final CharacterClass cls;

  /// O que a IA escreveu e precisou ser ajustado ou descartado (para teste e
  /// depuração; não é mostrado ao jogador).
  final List<String> problems;
}

int _clamp(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

final RegExp _int = RegExp(r'[-−+]?\s*\d+');

int? _firstInt(String s) {
  final m = _int.firstMatch(s);
  if (m == null) return null;
  return int.tryParse(m.group(0)!.replaceAll('−', '-').replaceAll(' ', ''));
}

/// Formato pedido à IA (uma informação por linha):
///
/// ```
/// PV: 12 | 2          (inicial | por nível)
/// PM: 6 | 2
/// PERICIAS: Luta +2, Mira +1, Furtividade -1
/// HABILIDADE: Nome | efeito curto
/// ARMA: Nome | 1d6 | Luta | fisico
/// ARMADURA: Nome | 1
/// ITEM: Nome
/// ```
///
/// Tudo é validado e ajustado às faixas do sistema; o que não servir é
/// substituído por valores seguros. Nunca lança exceção.
CustomClassResult parseCustomClass({
  required String className,
  required String raw,
  required List<String> damageTypes,
}) {
  final problems = <String>[];
  final lines = <String, String>{};
  for (final line in raw.split('\n')) {
    final i = line.indexOf(':');
    if (i < 1) continue;
    final key = line
        .substring(0, i)
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-ZÀ-Ý]'), '')
        .replaceAll('Í', 'I')
        .replaceAll('Ç', 'C')
        .replaceAll('Ã', 'A')
        .replaceAll('Á', 'A')
        .replaceAll('É', 'E');
    lines.putIfAbsent(key, () => line.substring(i + 1).trim());
  }

  (int, int) pair(
    String? text,
    int a,
    int b,
    int lo1,
    int hi1,
    int lo2,
    int hi2,
  ) {
    final nums = _int
        .allMatches(text ?? '')
        .map((m) => _firstInt(m.group(0)!))
        .toList();
    var x = nums.isNotEmpty ? nums[0] : null;
    var y = nums.length > 1 ? nums[1] : null;
    if (x == null || x < lo1 || x > hi1) {
      if (text != null) problems.add('Valor inicial ajustado: "$text".');
      x = _clamp(x ?? a, lo1, hi1);
    }
    if (y == null || y < lo2 || y > hi2) {
      if (text != null) problems.add('Valor por nível ajustado: "$text".');
      y = _clamp(y ?? b, lo2, hi2);
    }
    return (x, y);
  }

  final (hp, hpLevel) = pair(
    lines['PV'],
    12,
    2,
    minClassHp,
    maxClassHp,
    minHpPerLevel,
    maxHpPerLevel,
  );
  final (mp, mpLevel) = pair(
    lines['PM'],
    6,
    2,
    minClassMp,
    maxClassMp,
    minMpPerLevel,
    maxMpPerLevel,
  );

  // Perícias: a IA indica as que importam; o app completa até a regra do
  // sistema (12 diferentes de zero, 3 negativas…).
  final aiSkills = <String, int>{};
  final pat = RegExp(r'([A-Za-zÀ-ÿ ]+?)\s*([+\-−]\s*\d+|\d+)');
  for (final m in pat.allMatches(lines['PERICIAS'] ?? '')) {
    final def = findSkill(m.group(1)!.trim());
    final v = _firstInt(m.group(2)!);
    if (def == null || v == null) {
      problems.add('Perícia descartada: "${m.group(0)}".');
      continue;
    }
    aiSkills[def.id] = _clamp(v, minStartingSkill, maxStartingSkill);
  }
  final skills = _resolveSkills(aiSkills, problems);

  // Itens.
  final items = <Item>[];
  final weapon = (lines['ARMA'] ?? '').split('|').map((e) => e.trim()).toList();
  if (weapon.isNotEmpty && weapon.first.isNotEmpty) {
    var dice = '1d6';
    if (weapon.length > 1) {
      try {
        final d = DiceExpression.parse(weapon[1]);
        final max = d.count * d.sides + d.modifier;
        if (max <= damageCapForLevel(1)) {
          dice = d.toString();
        } else {
          problems.add('Dano da arma acima do limite: "${weapon[1]}".');
        }
      } on FormatException {
        problems.add('Dado inválido na arma: "${weapon[1]}".');
      }
    }
    final skill = weapon.length > 2 ? findSkill(weapon[2])?.id : null;
    var type = weapon.length > 3 ? weapon[3].toLowerCase().trim() : 'fisico';
    if (!damageTypes.contains(type)) type = 'fisico';
    items.add(
      makeItem(
        'arma_inicial',
        weapon.first,
        slot: EquipSlot.rightHand,
        dice: dice,
        skill: skill ?? 'luta',
        type: type,
      ),
    );
  } else {
    items.add(
      makeItem(
        'arma_inicial',
        'Arma simples',
        slot: EquipSlot.rightHand,
        dice: '1d4',
        skill: 'luta',
      ),
    );
  }
  final armor = (lines['ARMADURA'] ?? '')
      .split('|')
      .map((e) => e.trim())
      .toList();
  if (armor.isNotEmpty && armor.first.isNotEmpty) {
    final ac = _clamp(armor.length > 1 ? (_firstInt(armor[1]) ?? 1) : 1, 0, 2);
    items.add(
      makeItem(
        'armadura_inicial',
        armor.first,
        slot: EquipSlot.torso,
        ac: ac,
        bulk: ItemBulk.medium,
      ),
    );
  }
  final extra = (lines['ITEM'] ?? '').trim();
  if (extra.isNotEmpty && extra.length <= 40) {
    items.add(makeItem('item_inicial', extra, bulk: ItemBulk.small));
  }
  items.add(makeItem('racao', 'Ração', bulk: ItemBulk.tiny, quantity: 2));

  // Habilidade base: passiva e barata (+PV máximo).
  final ab = (lines['HABILIDADE'] ?? '')
      .split('|')
      .map((e) => e.trim())
      .toList();
  final abilityName =
      ab.isNotEmpty && ab.first.isNotEmpty && ab.first.length <= 40
      ? ab.first
      : 'Treino da Classe';
  final abilityEffect = ab.length > 1 && ab[1].length <= 140
      ? ab[1]
      : 'Preparo da classe: +2 PV máximos.';

  final cls = CharacterClass(
    id: customClassId,
    name: className.trim().isEmpty ? 'Aventureiro' : className.trim(),
    summary: '',
    hpStart: hp,
    mpStart: mp,
    hpPerLevel: hpLevel,
    mpPerLevel: mpLevel,
    startingSkills: skills,
    baseAbility: () => makeAbility(
      'habilidade_base',
      abilityName,
      AbilityType.passive,
      hpBonus: 2,
      effect: abilityEffect,
    ),
    startingItems: () => items.map((i) => i.copyWith()).toList(),
  );
  return CustomClassResult(cls, problems);
}

/// Classe segura quando a IA não responde nada aproveitável.
CustomClassResult fallbackClass(String className) => parseCustomClass(
  className: className,
  raw: '',
  damageTypes: const ['fisico'],
);

/// Valores base (equilibrados, aprovados pela regra do sistema) sobre os quais
/// as escolhas da IA são aplicadas.
const Map<String, int> _baseSkills = {
  'luta': 1,
  'mira': 1,
  'iniciativa': 1,
  'percepcao': 1,
  'vontade': 1,
  'persuasao': 1,
  'empatia': 1,
  'sobrevivencia': 2,
  'enganacao': -1,
  'intimidacao': -1,
  'arcanismo': -1,
  'fe': -1,
  'ocultismo': -1,
  'atuacao': -2,
};

Map<String, int> _resolveSkills(Map<String, int> ai, List<String> problems) {
  // 1. Escolhas da IA por cima da base; se a regra reclamar, zera valores da
  // base (nunca os da IA) um a um, começando pelo valor mais repetido.
  final repaired = _repair({..._baseSkills, ...ai}, ai.keys.toSet());
  if (repaired != null) {
    if (repaired.length != {..._baseSkills, ...ai}.length) {
      problems.add('Perícias da base ajustadas.');
    }
    return _clean(repaired);
  }

  // 2. Normaliza as escolhas: a melhor vira +3, a seguinte +2, as demais
  // positivas +1 e as negativas −1.
  final pos = ai.entries.where((e) => e.value > 0).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final norm = <String, int>{};
  for (var i = 0; i < pos.length; i++) {
    norm[pos[i].key] = i == 0 ? 3 : (i == 1 ? 2 : 1);
  }
  for (final e in ai.entries.where((e) => e.value < 0)) {
    norm[e.key] = -1;
  }
  final second = _repair({..._baseSkills, ...norm}, norm.keys.toSet());
  if (second != null) {
    problems.add('Perícias normalizadas.');
    return _clean(second);
  }

  // 3. Base.
  problems.add('Perícias da IA descartadas; base usada.');
  return _clean(_baseSkills);
}

Map<String, int>? _repair(Map<String, int> start, Set<String> locked) {
  final m = {...start};
  for (var i = 0; i < 40; i++) {
    if (validateStartingSkills(m).isEmpty) return m;
    final counts = <int, int>{};
    for (final e in m.entries) {
      if (e.value != 0 && !locked.contains(e.key)) {
        counts[e.value] = (counts[e.value] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final target = counts.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
    final key = m.entries
        .firstWhere((e) => e.value == target && !locked.contains(e.key))
        .key;
    m[key] = 0;
  }
  return validateStartingSkills(m).isEmpty ? m : null;
}

Map<String, int> _clean(Map<String, int> m) => {
  for (final e in m.entries)
    if (e.value != 0) e.key: e.value,
};

String _primarySkill(Map<String, int> skills) {
  var best = '';
  var bestV = -99;
  for (final e in skills.entries) {
    if (e.value > bestV) {
      best = e.key;
      bestV = e.value;
    }
  }
  return best;
}

/// Desbloqueios de uma classe criada pelo jogador, calculados pela ficha: o
/// bônus vai para a melhor perícia atual.
List<String> genericUnlocks(Character c, int level) {
  final notes = <String>[];
  if (c.classId != customClassId) return notes;
  switch (level) {
    case 2 || 5 || 8:
      final id = _primarySkill({
        for (final e in c.skills.entries) e.key: e.value.value,
      });
      final s = c.skills[id]!;
      s.value = (s.value + 1).clamp(minSkillValue, maxSkillValue);
      notes.add('${skillsById[id]!.label} +1');
    case 3:
      final skill = c.mainWeapon?.attackSkill ?? 'luta';
      final a = makeAbility(
        'golpe_especial',
        'Golpe Especial',
        AbilityType.technique,
        pm: 1,
        cooldown: 2,
        skill: skill,
        dice: '1d4',
        effect: 'Golpe preparado com o que a classe treinou.',
      );
      c.abilities.add(a);
      notes.add('Nova habilidade: ${a.name}');
    case 6:
      c.baseDr['fisico'] = (c.baseDr['fisico'] ?? 0) + 1;
      notes.add('RD fisico +1');
    case 10:
      c.levelAcBonus += 1;
      notes.add('CA +1');
  }
  return notes;
}
