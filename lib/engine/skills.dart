/// As 24 perícias universais do sistema (iguais em todos os mundos).
///
/// Fonte: `contexto-sistema-chat.md`, seções 4.3 e 4.5. Os "usos da 1ª
/// melhora" são o ponto de partida do treino por uso.
enum SkillGroup {
  corpo('Corpo'),
  mente('Mente'),
  carisma('Carisma'),
  mistico('Místico');

  const SkillGroup(this.label);
  final String label;
}

class SkillDef {
  const SkillDef(this.id, this.label, this.group, this.baseUses);

  final String id;
  final String label;
  final SkillGroup group;

  /// Usos necessários para a 1ª melhora.
  final int baseUses;
}

/// Valor mínimo e máximo de uma perícia depois da criação.
const int minSkillValue = -5;
const int maxSkillValue = 15;

/// Faixa permitida para as perícias iniciais de uma classe.
const int minStartingSkill = -3;
const int maxStartingSkill = 4;

/// Usos da 1ª melhora para uma perícia fora da tabela.
const int fallbackBaseUses = 4;

const List<SkillDef> skillDefs = [
  // Corpo
  SkillDef('luta', 'Luta', SkillGroup.corpo, 6),
  SkillDef('mira', 'Mira', SkillGroup.corpo, 5),
  SkillDef('atletismo', 'Atletismo', SkillGroup.corpo, 5),
  SkillDef('acrobacia', 'Acrobacia', SkillGroup.corpo, 3),
  SkillDef('furtividade', 'Furtividade', SkillGroup.corpo, 4),
  SkillDef('ladinagem', 'Ladinagem', SkillGroup.corpo, 3),
  SkillDef('vigor', 'Vigor', SkillGroup.corpo, 3),
  SkillDef('iniciativa', 'Iniciativa', SkillGroup.corpo, 6),
  // Mente
  SkillDef('percepcao', 'Percepção', SkillGroup.mente, 5),
  SkillDef('investigacao', 'Investigação', SkillGroup.mente, 4),
  SkillDef('conhecimento', 'Conhecimento', SkillGroup.mente, 3),
  SkillDef('medicina', 'Medicina', SkillGroup.mente, 2),
  SkillDef('sobrevivencia', 'Sobrevivência', SkillGroup.mente, 3),
  SkillDef('vontade', 'Vontade', SkillGroup.mente, 4),
  // Carisma
  SkillDef('persuasao', 'Persuasão', SkillGroup.carisma, 5),
  SkillDef('enganacao', 'Enganação', SkillGroup.carisma, 4),
  SkillDef('intimidacao', 'Intimidação', SkillGroup.carisma, 4),
  SkillDef('empatia', 'Empatia', SkillGroup.carisma, 4),
  SkillDef('atuacao', 'Atuação', SkillGroup.carisma, 2),
  // Místico
  SkillDef('arcanismo', 'Arcanismo', SkillGroup.mistico, 3),
  SkillDef('canalizacao', 'Canalização', SkillGroup.mistico, 3),
  SkillDef('fe', 'Fé', SkillGroup.mistico, 2),
  SkillDef('ocultismo', 'Ocultismo', SkillGroup.mistico, 2),
  SkillDef('sensibilidade', 'Sensibilidade', SkillGroup.mistico, 2),
];

final Map<String, SkillDef> skillsById = {for (final s in skillDefs) s.id: s};

bool isSkillId(String id) => skillsById.containsKey(id);

/// Procura uma perícia pelo id ou pelo nome, ignorando acentos e caixa
/// (o Mestre local pode escrever "Percepção" ou "percepcao").
SkillDef? findSkill(String text) {
  final key = _plain(text);
  if (key.isEmpty) return null;
  for (final s in skillDefs) {
    if (s.id == key || _plain(s.label) == key) return s;
  }
  return null;
}

String _plain(String input) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const to = 'aaaaaeeeeiiiiooooouuuucn';
  final b = StringBuffer();
  for (final r in input.toLowerCase().trim().runes) {
    final c = String.fromCharCode(r);
    final i = from.indexOf(c);
    b.write(i >= 0 ? to[i] : c);
  }
  return b.toString().replaceAll(RegExp(r'[\s_-]+'), '');
}
