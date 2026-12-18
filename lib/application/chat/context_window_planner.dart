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
    this.trimTarget = 0.6,
  });

  /// Quando o histórico não cabe, o corte deixa só esta fração do orçamento
  /// para o histórico. Assim o chat do runtime (que precisa ser reconstruído
  /// a cada corte) é refeito de tempos em tempos, e não a cada mensagem.
  final double trimTarget;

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
  }) => planWindow(
    systemPrompt: systemPrompt,
    previous: previous,
    userMessage: userMessage,
    settings: settings,
  ).turns;

  /// Como [plan], informando também a partir de qual mensagem de [previous]
  /// o histórico enviado começa (`firstIndex`), para o chamador não reavaliar
  /// mensagens que já saíram da janela.
  ContextPlan planWindow({
    required String systemPrompt,
    required List<ChatMessage> previous,
    required String userMessage,
    required InferenceSettings settings,
  }) {
    final budget = historyBudget(
      systemPrompt: systemPrompt,
      userMessage: userMessage,
      settings: settings,
    );
    if (budget <= 0) return ContextPlan(const [], previous.length);

    final turns = _merge(previous);
    final total = turns.fold<int>(0, (a, t) => a + estimateTokens(t.text));
    // Cabe tudo: envia tudo. Senão, corta até a meta, deixando folga.
    var remaining = total <= budget ? budget : (budget * trimTarget).floor();
    var start = turns.length;
    for (var i = turns.length - 1; i >= 0; i--) {
      final cost = estimateTokens(turns[i].text);
      if (cost > remaining) break;
      remaining -= cost;
      start = i;
    }
    // O histórico deve começar por uma fala do jogador.
    while (start < turns.length && turns[start].role != TurnRole.user) {
      start++;
    }
    var end = turns.length;
    // E terminar com o Mestre, já que a próxima entrada é do jogador.
    if (end > start && turns[end - 1].role == TurnRole.user) end--;
    final chosen = turns.sublist(start, end);
    return ContextPlan([
      for (final t in chosen) ConversationTurn(t.role, t.text),
    ], start < turns.length ? turns[start].firstIndex : previous.length);
  }

  /// Junta mensagens seguidas do mesmo papel (por exemplo, quando uma geração
  /// falhou e o jogador escreveu de novo), mantendo a alternância.
  static List<_Turn> _merge(List<ChatMessage> messages) {
    final out = <_Turn>[];
    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      // Imagens nunca entram no contexto.
      if (!message.role.inContext) continue;
      final text = contextText(message).trim();
      if (text.isEmpty) continue;
      final role = message.role.isAssistant
          ? TurnRole.assistant
          : TurnRole.user;
      if (out.isNotEmpty && out.last.role == role) {
        out[out.length - 1] = _Turn(
          role,
          '${out.last.text}\n\n$text',
          out.last.firstIndex,
        );
      } else {
        out.add(_Turn(role, text, i));
      }
    }
    return out;
  }
}

/// Texto com que a mensagem entra no contexto do modelo.
String contextText(ChatMessage m) =>
    m.role == MessageRole.event ? '[Sistema] ${m.content}' : m.content;

class ContextPlan {
  const ContextPlan(this.turns, this.firstIndex);

  final List<ConversationTurn> turns;

  /// Índice, em `previous`, da primeira mensagem enviada (ou o tamanho de
  /// `previous` se nenhuma coube).
  final int firstIndex;
}

class _Turn {
  const _Turn(this.role, this.text, this.firstIndex);

  final TurnRole role;
  final String text;
  final int firstIndex;
}
