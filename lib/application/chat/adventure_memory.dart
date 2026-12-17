import '../../domain/entities/memory_note.dart';
import 'context_window_planner.dart';

/// Memória fixa da aventura.
///
/// Fluxo: o Mestre (a IA) julga o que é importante e, quando algo é, termina
/// a resposta com `[[MEMÓRIA: ...]]`. O app tira a marcação do texto exibido,
/// salva o ponto como [MemoryNote] e passa a incluir todos os pontos no prompt
/// de sistema. Quando o contexto enche, o app deixa de enviar as mensagens
/// mais antigas, mas elas e os pontos continuam salvos no aparelho.
abstract final class AdventureMemory {
  static final RegExp _tag = RegExp(
    r'\[\[\s*MEM[ÓO]RIA\s*:(.*?)\]\]',
    caseSensitive: false,
    dotAll: true,
  );

  /// Tamanho máximo de um ponto (o restante é cortado).
  static const int maxNoteChars = 280;

  /// Fração da janela de contexto reservada para a memória fixa.
  static const double contextShare = 0.30;

  /// Pontos pedidos pelo Mestre na [text], já limpos.
  static List<String> extract(String text) => [
    for (final m in _tag.allMatches(text))
      if (_clean(m.group(1) ?? '').isNotEmpty) _clean(m.group(1)!),
  ];

  /// Texto sem as marcações. Com [streaming], também esconde uma marcação
  /// ainda incompleta no fim, para ela não "piscar" na tela.
  static String visibleText(String text, {bool streaming = false}) {
    var out = text.replaceAll(_tag, '');
    if (streaming) {
      final open = out.lastIndexOf('[[');
      if (open >= 0) {
        out = out.substring(0, open);
      } else if (out.endsWith('[')) {
        out = out.substring(0, out.length - 1);
      }
    }
    return streaming ? out.trimLeft() : out.trim();
  }

  static String _clean(String raw) {
    final one = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    return one.length <= maxNoteChars
        ? one
        : '${one.substring(0, maxNoteChars - 1)}…';
  }

  /// Chave para ignorar um ponto repetido.
  static String _key(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .trim();

  /// Pontos de [candidates] que ainda não estão em [existing].
  static List<String> newOnly(
    List<String> candidates,
    List<MemoryNote> existing,
  ) {
    final seen = {for (final n in existing) _key(n.text)};
    final out = <String>[];
    for (final c in candidates) {
      if (seen.add(_key(c))) out.add(c);
    }
    return out;
  }

  /// Prompt de sistema = [base] + memória fixa dentro do orçamento de
  /// [contextTokens]. Entram os pontos mais recentes primeiro; se nem todos
  /// cabem, avisa quantos ficaram de fora (continuam salvos).
  static String compose({
    required String base,
    required List<MemoryNote> notes,
    required int contextTokens,
    ContextWindowPlanner planner = const ContextWindowPlanner(),
  }) {
    if (notes.isEmpty) return base;
    var budget = (contextTokens * contextShare).floor();
    final chosen = <MemoryNote>[];
    for (var i = notes.length - 1; i >= 0; i--) {
      final cost = planner.estimateTokens('- ${notes[i].text}\n');
      if (cost > budget) break;
      budget -= cost;
      chosen.add(notes[i]);
    }
    final omitted = notes.length - chosen.length;
    final b = StringBuffer(base)
      ..writeln()
      ..writeln()
      ..writeln(
        'MEMÓRIA FIXA DA AVENTURA (fatos importantes que já aconteceram; '
        'trate como verdade estabelecida):',
      );
    if (omitted > 0) {
      b.writeln(
        '(Os $omitted pontos mais antigos não cabem aqui, mas continuam '
        'salvos.)',
      );
    }
    for (final n in chosen.reversed) {
      b.writeln('- ${n.text}');
    }
    return b.toString().trimRight();
  }
}
