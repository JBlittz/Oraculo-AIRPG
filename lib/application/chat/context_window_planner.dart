import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/inference_settings.dart';

/// Escolhe quais mensagens recentes cabem na janela de contexto.
///
/// O tamanho em tokens é ESTIMADO por caracteres ([charsPerToken]), pois o
/// runtime não expõe um contador de tokens. O valor padrão (3 caracteres por
/// token) é uma estimativa conservadora para português, não uma medição do
/// tokenizador do Gemma. Se a estimativa falhar, o provider ainda recebe
/// `ContextLimitException` e recorta o histórico.
class ContextWindowPlanner {
  const ContextWindowPlanner({
    this.charsPerToken = 3.0,
    this.prefillReserveTokens = 128,
    this.perTurnOverheadTokens = 8,
  });

  final double charsPerToken;

  /// Posições finais da janela que o LiteRT-LM não usa para entrada (menor
  /// assinatura de prefill do pacote genérico do Gemma 4: 128).
  final int prefillReserveTokens;

  /// Marcadores de turno do template de chat (estimativa).
  final int perTurnOverheadTokens;

  int estimateTokens(String text) =>
      (text.length / charsPerToken).ceil() + perTurnOverheadTokens;

  int historyBudget({
    required String systemPrompt,
    required String userMessage,
    required InferenceSettings settings,
  }) {
    final fixed =
        settings.maxOutputTokens +
        prefillReserveTokens +
        estimateTokens(systemPrompt) +
        estimateTokens(userMessage);
    return settings.contextTokens - fixed;
  }

  /// [previous] em ordem cronológica, sem a mensagem atual.
  List<ConversationTurn> plan({
    required String systemPrompt,
    required List<ChatMessage> previous,
    required String userMessage,
    required InferenceSettings settings,
  }) {
    var budget = historyBudget(
      systemPrompt: systemPrompt,
      userMessage: userMessage,
      settings: settings,
    );
    if (budget <= 0) return const [];

    final turns = _mergeConsecutive(previous);
    final selected = <ConversationTurn>[];
    for (var i = turns.length - 1; i >= 0; i--) {
      final cost = estimateTokens(turns[i].text);
      if (cost > budget) break;
      budget -= cost;
      selected.add(turns[i]);
    }
    var result = selected.reversed.toList();
    // O histórico deve começar por uma fala do jogador.
    while (result.isNotEmpty && result.first.role != TurnRole.user) {
      result = result.sublist(1);
    }
    // E terminar com o Mestre, já que a próxima entrada é do jogador.
    if (result.isNotEmpty && result.last.role == TurnRole.user) {
      result = result.sublist(0, result.length - 1);
    }
    return result;
  }

  /// Junta mensagens seguidas do mesmo papel (por exemplo, quando uma geração
  /// falhou e o jogador escreveu de novo), mantendo a alternância.
  static List<ConversationTurn> _mergeConsecutive(List<ChatMessage> messages) {
    final out = <ConversationTurn>[];
    for (final m in messages) {
      final text = m.content.trim();
      if (text.isEmpty) continue;
      final role = m.role == MessageRole.user
          ? TurnRole.user
          : TurnRole.assistant;
      if (out.isNotEmpty && out.last.role == role) {
        out[out.length - 1] = ConversationTurn(
          role,
          '${out.last.text}\n\n$text',
        );
      } else {
        out.add(ConversationTurn(role, text));
      }
    }
    return out;
  }
}
