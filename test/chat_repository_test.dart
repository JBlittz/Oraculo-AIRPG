import 'package:airpg/domain/entities/chat_message.dart';
import 'package:airpg/infrastructure/database/app_database.dart';
import 'package:airpg/infrastructure/repositories/drift_chat_repository.dart';
import 'package:airpg/infrastructure/repositories/drift_model_repository.dart';
import 'package:airpg/domain/entities/model_installation.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftChatRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftChatRepository(db);
  });
  tearDown(() => db.close());

  ChatMessage msg(String session, int i, MessageRole role) => ChatMessage(
    id: 'm$i',
    sessionId: session,
    role: role,
    content: 'mensagem $i',
    createdAt: DateTime(2026, 1, 1).add(Duration(seconds: i)),
    modelId: 'gemma',
  );

  test('salva e recupera mensagens em ordem, com limite', () async {
    final s = await repo.createSession(title: 'Aventura', modelId: 'gemma');
    for (var i = 0; i < 10; i++) {
      await repo.addMessage(
        msg(s.id, i, i.isEven ? MessageRole.user : MessageRole.master),
      );
    }
    final recent = await repo.recentMessages(s.id, limit: 4);
    expect(recent.map((m) => m.id), ['m6', 'm7', 'm8', 'm9']);
    final older = await repo.messagesBefore(
      s.id,
      recent.first.createdAt,
      limit: 3,
    );
    expect(older.map((m) => m.id), ['m3', 'm4', 'm5']);
    expect(await repo.countMessages(s.id), 10);
    final updated = await repo.getSession(s.id);
    expect(
      updated!.updatedAt,
      DateTime(2026, 1, 1).add(const Duration(seconds: 9)),
    );
  });

  test('métricas e status sobrevivem ao banco', () async {
    final s = await repo.createSession(title: 't');
    await repo.addMessage(
      ChatMessage(
        id: 'x',
        sessionId: s.id,
        role: MessageRole.master,
        content: 'parcial',
        createdAt: DateTime(2026),
        status: MessageStatus.interrupted,
        metrics: const GenerationMetrics(
          timeToFirstChunk: Duration(milliseconds: 800),
          totalDuration: Duration(seconds: 5),
          chunkCount: 41,
          characterCount: 200,
          backend: 'gpu',
        ),
      ),
    );
    final m = (await repo.recentMessages(s.id)).single;
    expect(m.status, MessageStatus.interrupted);
    expect(m.metrics!.chunkCount, 41);
    expect(m.metrics!.chunksPerSecond, closeTo(40 / 4.2, 0.01));
  });

  test('excluir conversa apaga as mensagens dela', () async {
    final a = await repo.createSession(title: 'a');
    final b = await repo.createSession(title: 'b');
    await repo.addMessage(msg(a.id, 1, MessageRole.user));
    await repo.addMessage(msg(b.id, 2, MessageRole.user));
    await repo.deleteSession(a.id);
    expect(await repo.getSession(a.id), isNull);
    expect(await repo.countMessages(a.id), 0);
    expect(await repo.countMessages(b.id), 1);
  });

  test('remover o registro do modelo não toca nas conversas', () async {
    final models = DriftModelRepository(db);
    await models.saveInstallation(
      const ModelInstallation(
        modelId: 'gemma',
        status: InstallStatus.installed,
      ),
    );
    final s = await repo.createSession(title: 'a', modelId: 'gemma');
    await repo.addMessage(msg(s.id, 1, MessageRole.user));
    await models.deleteInstallation('gemma');
    expect(await models.getInstallation('gemma'), isNull);
    expect(await repo.countMessages(s.id), 1);
  });

  test('lista sessões pela última atualização com prévia', () async {
    final a = await repo.createSession(title: 'a');
    final b = await repo.createSession(title: 'b');
    await repo.addMessage(msg(a.id, 50, MessageRole.user));
    await repo.addMessage(msg(b.id, 10, MessageRole.user));
    final list = await repo.watchSessions().first;
    expect(list.map((s) => s.title), ['a', 'b']);
    expect(list.first.lastMessagePreview, 'mensagem 50');
  });
}
