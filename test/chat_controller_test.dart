import 'dart:async';
import 'dart:io';

import 'package:airpg/application/chat/chat_controller.dart';
import 'package:airpg/application/models/model_installation_controller.dart';
import 'package:airpg/application/prompts/prompt_registry.dart';
import 'package:airpg/application/runtime/model_runtime_controller.dart';
import 'package:airpg/domain/ai/local_ai_provider.dart';
import 'package:airpg/domain/entities/chat_message.dart';
import 'package:airpg/domain/services/model_storage.dart';
import 'package:airpg/infrastructure/database/app_database.dart';
import 'package:airpg/infrastructure/repositories/drift_chat_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;
  late DriftChatRepository chats;
  late FakeProvider provider;
  late ModelInstallationController installs;
  late ModelRuntimeController runtime;

  Future<void> setup({bool install = true}) async {
    root = await Directory.systemTemp.createTemp('chat');
    db = AppDatabase(NativeDatabase.memory());
    chats = DriftChatRepository(db);
    provider = FakeProvider();
    installs = ModelInstallationController(
      catalog: const [testModel],
      repository: InMemoryModelRepository(),
      storage: ModelStorage(root),
      downloader: FakeDownloader(),
      hasher: FakeHasher('expected-sha'),
      device: FakeDevice(),
      providers: {'fake': provider},
    );
    await installs.initialize();
    if (install) await installs.startInstall(testModel);
    runtime = ModelRuntimeController(
      providers: {'fake': provider},
      installations: installs,
      settingsRepository: InMemorySettingsRepository(),
    );
    await runtime.initialize();
  }

  tearDown(() async {
    runtime.dispose();
    await db.close();
    await root.delete(recursive: true);
  });

  test(
    'primeiro envio cria a conversa, carrega o modelo e salva tudo',
    () async {
      await setup();
      final chat = ChatController(repository: chats, runtime: runtime);
      expect(await chat.send('Acordo numa cela escura.'), isTrue);

      expect(provider.loads, 1);
      expect(chat.sessionId, isNotNull);
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [MessageRole.user, MessageRole.master]);
      expect(saved.last.content, 'Olá, aventureiro.');
      expect(saved.last.metrics!.chunkCount, 2);
      final session = await chats.getSession(chat.sessionId!);
      expect(session!.title, 'Acordo numa cela escura.');
      expect(session.promptVersion, PromptRegistry.current.version);
      expect(
        provider.requests.single.systemPrompt,
        PromptRegistry.current.text,
      );
      chat.dispose();
    },
  );

  test('segundo envio leva o histórico anterior ao modelo', () async {
    await setup();
    final chat = ChatController(repository: chats, runtime: runtime);
    await chat.send('Primeira ação');
    await chat.send('Segunda ação');
    final second = provider.requests.last;
    expect(second.history.map((t) => t.text), [
      'Primeira ação',
      'Olá, aventureiro.',
    ]);
    expect(second.conversationId, chat.sessionId);
    chat.dispose();
  });

  test('interromper salva a resposta parcial como interrompida', () async {
    await setup();
    provider.gate = Completer<void>();
    final chat = ChatController(repository: chats, runtime: runtime);
    final sending = chat.send('Ataco o guarda.');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(chat.phase, ChatPhase.generating);

    expect(chat.streamingText.value, 'Olá, ');

    // Interrompe antes do segundo fragmento.
    await chat.stop();
    provider.gate!.complete();
    await sending;
    final saved = await chats.recentMessages(chat.sessionId!);
    expect(saved.last.role, MessageRole.master);
    expect(saved.last.status, MessageStatus.interrupted);
    expect(saved.last.content, 'Olá,');
    chat.dispose();
  });

  test('envios concorrentes são recusados', () async {
    await setup();
    provider.gate = Completer<void>();
    final chat = ChatController(repository: chats, runtime: runtime);
    final first = chat.send('um');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(await chat.send('dois'), isFalse);
    provider.gate!.complete();
    await first;
    expect(provider.requests, hasLength(1));
    chat.dispose();
  });

  test('sem modelo instalado: erro claro e nada é enviado', () async {
    await setup(install: false);
    final chat = ChatController(repository: chats, runtime: runtime);
    expect(await chat.send('olá'), isFalse);
    expect(chat.error, contains('Nenhum modelo instalado'));
    expect(provider.loads, 0);
    expect(chat.sessionId, isNull);
    chat.dispose();
  });

  test(
    'falha do modelo mantém a mensagem do jogador e mostra o erro',
    () async {
      await setup();
      provider.failWith = const AiProviderException(
        AiErrorKind.outOfMemory,
        'Sem memória',
      );
      final chat = ChatController(repository: chats, runtime: runtime);
      await chat.send('olá');
      expect(chat.error, 'Sem memória');
      expect(chat.phase, ChatPhase.idle);
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.single.role, MessageRole.user);
      chat.dispose();
    },
  );

  test('reabrir a conversa restaura o histórico', () async {
    await setup();
    final chat = ChatController(repository: chats, runtime: runtime);
    await chat.send('Olho em volta.');
    final id = chat.sessionId!;
    chat.dispose();

    final reopened = ChatController(
      repository: chats,
      runtime: runtime,
      sessionId: id,
    );
    await reopened.load();
    expect(reopened.messages, hasLength(2));
    expect(reopened.session!.id, id);
    reopened.dispose();
  });
}
