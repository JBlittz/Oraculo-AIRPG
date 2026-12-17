import 'package:airpg/application/chat/context_window_planner.dart';
import 'package:airpg/domain/ai/local_ai_provider.dart';
import 'package:airpg/domain/entities/chat_message.dart';
import 'package:airpg/domain/entities/inference_settings.dart';
import 'package:flutter_test/flutter_test.dart';

ChatMessage _m(MessageRole r, String text, int i) => ChatMessage(
  id: '$i',
  sessionId: 's',
  role: r,
  content: text,
  createdAt: DateTime(2026, 1, 1, 0, 0, i),
);

void main() {
  const planner = ContextWindowPlanner();
  const settings = InferenceSettings(
    performanceMode: PerformanceMode.slow,
    maxOutputTokens: 512,
  );

  test('mantém tudo quando cabe, começando pelo jogador', () {
    final msgs = [
      _m(MessageRole.user, 'Entro na taverna.', 0),
      _m(MessageRole.master, 'O taverneiro ergue os olhos.', 1),
    ];
    final turns = planner.plan(
      systemPrompt: 'sys',
      previous: msgs,
      userMessage: 'Peço uma bebida.',
      settings: settings,
    );
    expect(turns.map((t) => t.role), [TurnRole.user, TurnRole.assistant]);
  });

  test('descarta as mensagens mais antigas quando não cabem', () {
    final msgs = <ChatMessage>[];
    for (var i = 0; i < 40; i++) {
      msgs.add(
        _m(i.isEven ? MessageRole.user : MessageRole.master, 'x' * 300, i),
      );
    }
    final turns = planner.plan(
      systemPrompt: 'sys',
      previous: msgs,
      userMessage: 'agora',
      settings: settings,
    );
    expect(turns.length, lessThan(msgs.length));
    expect(turns.first.role, TurnRole.user);
    expect(turns.last.role, TurnRole.assistant);
    final used = turns.fold<int>(
      0,
      (a, t) => a + planner.estimateTokens(t.text),
    );
    expect(
      used,
      lessThanOrEqualTo(
        planner.historyBudget(
          systemPrompt: 'sys',
          userMessage: 'agora',
          settings: settings,
        ),
      ),
    );
  });

  test('junta falas seguidas do jogador (geração que falhou)', () {
    final msgs = [
      _m(MessageRole.user, 'Abro a porta.', 0),
      _m(MessageRole.user, 'Abro a porta com cuidado.', 1),
      _m(MessageRole.master, 'A porta range.', 2),
    ];
    final turns = planner.plan(
      systemPrompt: 'sys',
      previous: msgs,
      userMessage: 'Entro.',
      settings: settings,
    );
    expect(turns.length, 2);
    expect(turns.first.text, contains('com cuidado'));
  });

  test('histórico terminando em fala do jogador é recortado', () {
    final msgs = [
      _m(MessageRole.user, 'a', 0),
      _m(MessageRole.master, 'b', 1),
      _m(MessageRole.user, 'c', 2),
    ];
    final turns = planner.plan(
      systemPrompt: 'sys',
      previous: msgs,
      userMessage: 'd',
      settings: settings,
    );
    expect(turns.last.role, TurnRole.assistant);
  });

  test('corte deixa folga e a janela só avança quando enche de novo', () {
    // 40 mensagens de ~100 tokens; orçamento ~1100 tokens.
    final msgs = <ChatMessage>[];
    for (var i = 0; i < 40; i++) {
      msgs.add(
        _m(i.isEven ? MessageRole.user : MessageRole.master, 'x' * 300, i),
      );
    }
    final budget = planner.historyBudget(
      systemPrompt: 'sys',
      userMessage: 'agora',
      settings: settings,
    );
    final first = planner.planWindow(
      systemPrompt: 'sys',
      previous: msgs,
      userMessage: 'agora',
      settings: settings,
    );
    final used = first.turns.fold<int>(
      0,
      (a, t) => a + planner.estimateTokens(t.text),
    );
    expect(used, lessThanOrEqualTo((budget * 0.6).floor()));
    expect(first.firstIndex, greaterThan(0));
    // Reavaliando só a partir de firstIndex, com 2 mensagens novas, cabe tudo:
    // nada é cortado de novo (o chat do runtime não precisa ser refeito).
    final window = [
      ...msgs.sublist(first.firstIndex),
      _m(MessageRole.user, 'y' * 300, 100),
      _m(MessageRole.master, 'y' * 300, 101),
    ];
    final second = planner.planWindow(
      systemPrompt: 'sys',
      previous: window,
      userMessage: 'agora',
      settings: settings,
    );
    expect(second.firstIndex, 0);
    expect(second.turns.length, window.length);
  });
}
