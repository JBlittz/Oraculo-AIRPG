import '../../engine/character.dart';
import '../../engine/combat.dart';
import '../../engine/skills.dart';

/// Trechos dinâmicos do prompt do Mestre em campanhas com regras: mundo,
/// resumo da ficha e combate. Compacto, por causa da janela de contexto.
abstract final class RpgPrompt {
  static String compose({
    required String base,
    required String worldText,
    required Character character,
    String? plan,
    Combat? combat,
    int? currentTurn,
  }) {
    final b = StringBuffer(base)
      ..write('\n\n')
      ..write(worldText)
      ..write('\n\n')
      ..write(sheet(character));
    if (plan != null && plan.trim().isNotEmpty) {
      b
        ..write('\n\nPLANO SECRETO (nunca revele ao jogador):\n')
        ..write(plan.trim());
    }
    if (combat != null) {
      b
        ..write('\n\n')
        ..write(combatSummary(combat, currentTurn ?? character.turn));
    }
    return b.toString();
  }

  /// Modo direto: respostas curtas e a vez volta logo ao jogador.
  static const String directModeText = '''
MODO DIRETO (ligado): escreva menos ainda. No máximo 2 parágrafos curtos, de 1 a 2 frases cada, e devolva a vez ao jogador a cada cena pequena. Não avance a história por conta própria: deixe o jogador decidir cada passo, e não resolva várias ações numa só resposta.''';

  /// Ficha resumida: o essencial para o Mestre narrar com coerência.
  static String sheet(Character c) {
    final skills = [
      for (final s in skillDefs)
        if (c.skillValue(s.id) != 0)
          '${s.label} ${c.skillValue(s.id) >= 0 ? '+' : ''}${c.skillValue(s.id)}',
    ];
    final items = [
      for (final i in c.inventory)
        i.quantity > 1 ? '${i.quantity}× ${i.name}' : i.name,
    ];
    final abilities = [for (final a in c.abilities) a.name];
    return '''
PERSONAGEM: ${c.name}, ${c.className} nível ${c.level}${c.appearance.isEmpty ? '' : '. Aparência: ${c.appearance}'}${c.background.isEmpty ? '' : '. História: ${c.background}'}.
Estado: ${c.status.label}; PV ${c.hp}/${c.maxHp}; PM ${c.mp}/${c.maxMp}; CA ${c.armorClass}.
Perícias: ${skills.isEmpty ? 'nenhuma' : skills.join(', ')}.
Habilidades: ${abilities.isEmpty ? 'nenhuma' : abilities.join(', ')}.
Itens: ${items.isEmpty ? 'nenhum' : items.join(', ')}.''';
  }

  static String combatSummary(Combat combat, int turn) {
    final lines = [
      for (final e in combat.combatants)
        '- ${e.name}${e.ally ? ' (aliado)' : ''}: ${e.state.label}',
    ];
    return 'COMBATE (rodada ${combat.round(turn)}, ordem: '
        '${combat.order().join(' > ')}):\n${lines.join('\n')}';
  }
}
