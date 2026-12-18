import 'dart:io';
import 'dart:typed_data';

import 'package:airpg/application/chat/chat_controller.dart';
import 'package:airpg/application/images/image_service.dart';
import 'package:airpg/application/models/model_installation_controller.dart';
import 'package:airpg/application/runtime/model_runtime_controller.dart';
import 'package:airpg/domain/ai/image_generator.dart';
import 'package:airpg/domain/ai/local_ai_provider.dart';
import 'package:airpg/domain/entities/ai_model.dart';
import 'package:airpg/domain/entities/campaign_image.dart';
import 'package:airpg/domain/entities/chat_message.dart';
import 'package:airpg/domain/entities/inference_settings.dart';
import 'package:airpg/domain/services/model_storage.dart';
import 'package:airpg/engine/world.dart';
import 'package:airpg/infrastructure/database/app_database.dart';
import 'package:airpg/infrastructure/repositories/drift_chat_repository.dart';
import 'package:airpg/infrastructure/storage/file_image_storage.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

const _imageModel = AIModel(
  id: 'img-test',
  displayName: 'Imagens de teste',
  vendor: 'Teste',
  description: 'Falso',
  format: '.gguf',
  license: 'x',
  licenseUrl: 'https://example.invalid/l',
  sourcePageUrl: 'https://example.invalid/m',
  artifact: ModelArtifactInfo(
    repository: 'org/img',
    revision: 'abc',
    path: 'img.gguf',
    sizeBytes: 1000,
    sha256: 'expected-sha',
  ),
  runtimeId: 'fake',
  runtimeModelType: 'sdxs',
  defaultContextTokens: 0,
  kind: ModelKind.image,
);

class _Scripted extends FakeProvider {
  final List<List<String>> script = [];

  @override
  Stream<GenerationEvent> generate(GenerationRequest request) {
    reply = script.isEmpty ? const ['Ok.'] : script.removeAt(0);
    return super.generate(request);
  }
}

class _FakeImages implements ImageGenerator {
  final prompts = <String>[];
  Object? failWith;

  @override
  Future<Uint8List> generate({
    required String modelPath,
    required String prompt,
    int? seed,
    void Function(double? fraction)? onProgress,
  }) async {
    if (failWith != null) throw failWith!;
    prompts.add(prompt);
    onProgress?.call(1);
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  Future<void> cancel() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;
  late DriftChatRepository chats;
  late _Scripted provider;
  late _FakeImages generator;
  late ModelInstallationController installs;
  late ModelRuntimeController runtime;
  late ImageService images;
  late InMemorySettingsRepository settings;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('campaign');
    db = AppDatabase(NativeDatabase.memory());
    chats = DriftChatRepository(db);
    provider = _Scripted();
    generator = _FakeImages();
    settings = InMemorySettingsRepository();
    installs = ModelInstallationController(
      catalog: const [testModel, _imageModel],
      repository: InMemoryModelRepository(),
      storage: ModelStorage(Directory('${root.path}/models')..createSync()),
      downloader: FakeDownloader(),
      hasher: FakeHasher('expected-sha'),
      device: FakeDevice(),
      providers: {'fake': provider},
    );
    await installs.initialize();
    await installs.startInstall(testModel);
    await installs.startInstall(_imageModel);
    runtime = ModelRuntimeController(
      providers: {'fake': provider},
      installations: installs,
      settingsRepository: settings,
    );
    await runtime.initialize();
    images = ImageService(
      model: _imageModel,
      installations: installs,
      settings: settings,
      generator: generator,
      storage: FileImageStorage(Directory('${root.path}/data')..createSync()),
      chats: chats,
    );
    await images.initialize();
  });

  tearDown(() async {
    images.dispose();
    runtime.dispose();
    await db.close();
    await root.delete(recursive: true);
  });

  ChatController newChat({List<ImageKind>? asked, bool allow = true}) {
    final c = ChatController(repository: chats, runtime: runtime, images: images)
      ..askImagePermission = (kind) async {
        asked?.add(kind);
        return allow;
      };
    return c;
  }

  group('imagens', () {
    test('Mestre pede antes de narrar: pergunta só o tipo, gera e narra depois',
        () async {
      provider.script.addAll([
        ['[[IMAGEM: lugar | ruined tower at dusk | dark fantasy painting]]'],
        ['Uma torre em ruínas.'],
      ]);
      final asked = <ImageKind>[];
      final chat = newChat(asked: asked);
      await chat.send('Chego ao vale.');

      expect(asked, [ImageKind.place]);
      expect(generator.prompts.single, contains('ruined tower at dusk'));
      expect(generator.prompts.single, contains('dark fantasy painting'));
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [
        MessageRole.user,
        MessageRole.image,
        MessageRole.master,
      ]);
      expect(saved.last.content, 'Uma torre em ruínas.');
      // A nova geração sabe que a imagem já foi mostrada…
      expect(provider.requests.last.systemPrompt, contains('já mostrou'));
      // …e a imagem nunca entra no histórico enviado.
      expect(provider.requests.last.history, isEmpty);
      expect(provider.requests.last.userMessage, 'Chego ao vale.');
      // Arquivo no disco, registro na galeria, estilo da campanha guardado.
      final gallery = await chats.images(chat.sessionId!);
      expect(gallery, hasLength(1));
      expect(File(images.pathOf(gallery.single)).existsSync(), isTrue);
      expect(chat.session!.imageStyle, 'dark fantasy painting');
      chat.dispose();
    });

    test('jogador recusa: narra normalmente e não gera nada', () async {
      provider.script.addAll([
        ['[[IMAGEM: figura | old witch | ink]]'],
        ['A bruxa sorri.'],
      ]);
      final chat = newChat(allow: false);
      await chat.send('Falo com a velha.');
      expect(generator.prompts, isEmpty);
      expect(provider.requests.last.systemPrompt, contains('não quis'));
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [MessageRole.user, MessageRole.master]);
      chat.dispose();
    });

    test('modelo de imagem desligado: ignora o pedido sem perguntar', () async {
      await images.setEnabled(false);
      provider.script.addAll([
        ['[[IMAGEM: figura | old witch | ink]]Olá.'],
      ]);
      final asked = <ImageKind>[];
      final chat = newChat(asked: asked);
      await chat.send('Oi');
      expect(asked, isEmpty);
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.last.content, 'Olá.');
      expect(settings.imageEnabled, isFalse);
      chat.dispose();
    });

    test('falha ao gerar: erro mostrado e narração segue', () async {
      generator.failWith = const ImageGenerationFailure('Sem memória.');
      provider.script.addAll([
        ['[[IMAGEM: objeto | rusty key | ink]]'],
        ['Uma chave.'],
      ]);
      final chat = newChat();
      await chat.send('Pego a chave.');
      expect(chat.error, 'Sem memória.');
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.last.content, 'Uma chave.');
      expect(await chats.images(chat.sessionId!), isEmpty);
      chat.dispose();
    });

    test('pedido depois da narração é oferecido depois, sem refazer o texto',
        () async {
      provider.script.addAll([
        ['O gigante ergue a cabeça.\n[[IMAGEM: figura | giant | oil painting]]'],
      ]);
      final asked = <ImageKind>[];
      final chat = newChat(asked: asked);
      await chat.send('Olho para cima.');
      expect(asked, [ImageKind.figure]);
      expect(provider.requests, hasLength(1));
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [
        MessageRole.user,
        MessageRole.master,
        MessageRole.image,
      ]);
      chat.dispose();
    });

    test('apagar a imagem remove arquivo, galeria e mensagem', () async {
      provider.script.addAll([
        ['[[IMAGEM: lugar | tower | ink]]'],
        ['Torre.'],
      ]);
      final chat = newChat();
      await chat.send('Vou.');
      final image = chat.gallery.single;
      final path = images.pathOf(image);
      await chat.deleteImage(image);
      expect(File(path).existsSync(), isFalse);
      expect(await chats.images(chat.sessionId!), isEmpty);
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.any((m) => m.role == MessageRole.image), isFalse);
      expect(chat.gallery, isEmpty);
      chat.dispose();
    });

    test('galeria: mais recente primeiro', () async {
      provider.script.addAll([
        ['[[IMAGEM: lugar | a quiet harbor | ink]]', 'x'],
        ['Um.'],
        ['[[IMAGEM: objeto | a brass lamp | ink]]'],
        ['Dois.'],
      ]);
      final chat = newChat();
      await chat.send('1');
      await chat.send('2');
      final g = chat.gallery;
      expect(g.map((i) => i.kind), [ImageKind.object, ImageKind.place]);
      chat.dispose();
    });
  });

  group('fundo', () {
    test('Mestre muda o fundo; travado, o fundo não muda', () async {
      provider.script.addAll([
        ['Noite.[[FUNDO: #0a0a20 | #ffcc00 | lua, estrela]]'],
        ['Dia.[[FUNDO: #203010 | #ffee00 | sol]]'],
      ]);
      final chat = newChat();
      await chat.send('Anoitece.');
      expect(chat.session!.background!.motifs, ['lua', 'estrela']);
      await chat.toggleBackgroundLock();
      expect(chat.session!.backgroundLocked, isTrue);
      await chat.send('Amanhece.');
      expect(chat.session!.background!.motifs, ['lua', 'estrela']);
      // O texto exibido não traz a marcação.
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.last.content, 'Dia.');
      chat.dispose();
    });

    test('mudar cor manual funciona mesmo travado e não entra no chat',
        () async {
      provider.script.addAll([['Oi.']]);
      final chat = newChat();
      await chat.send('Começo.');
      await chat.toggleBackgroundLock();
      provider.script.add(['[[FUNDO: #101830 | #44aaff | onda, navio]]']);
      expect(await chat.requestBackground('mar à noite'), isTrue);
      expect(chat.session!.background!.motifs, ['onda', 'navio']);
      expect(chat.session!.backgroundLocked, isTrue);
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [MessageRole.user, MessageRole.master]);
      expect(provider.requests.last.conversationId, startsWith('fundo-'));
      chat.dispose();
    });

    test('resposta inválida não muda o fundo e mostra erro', () async {
      provider.script.addAll([['Oi.']]);
      final chat = newChat();
      await chat.send('Começo.');
      provider.script.add(['não sei']);
      expect(await chat.requestBackground('algo'), isFalse);
      expect(chat.error, isNotNull);
      expect(chat.session!.background, isNull);
      chat.dispose();
    });
  });

  group('rascunho', () {
    test('é separado por campanha e some ao enviar', () async {
      final chat = newChat();
      await chat.saveDraft('rascunho novo');
      expect(await chat.loadDraft(), 'rascunho novo');
      await chat.send('rascunho novo');
      expect(await chats.loadDraft(null), '');
      await chat.saveDraft('segunda ideia');
      final other = newChat();
      expect(await other.loadDraft(), '');
      final again = ChatController(
        repository: chats,
        runtime: runtime,
        images: images,
        sessionId: chat.sessionId,
      );
      expect(await again.loadDraft(), 'segunda ideia');
      chat.dispose();
      other.dispose();
      again.dispose();
    });
  });

  group('campanha com regras', () {
    Future<ChatController> rpg() async {
      final hero = cinzasDeVelmora.createCharacter(
        cls: juramentado,
        name: 'Ana',
      );
      final s = await chats.createSession(
        title: 'Velmora',
        promptId: 'game_master_rpg',
        promptVersion: 1,
        worldId: cinzasDeVelmora.id,
        character: hero,
      );
      final chat = ChatController(
        repository: chats,
        runtime: runtime,
        images: images,
        sessionId: s.id,
      )..askImagePermission = (_) async => true;
      await chat.load();
      return chat;
    }

    test('abertura usa mensagem oculta e o prompt traz mundo e ficha',
        () async {
      provider.script.add(['A taverna fede a fumaça.']);
      final chat = await rpg();
      await chat.begin();
      final req = provider.requests.single;
      expect(req.systemPrompt, contains('Cinzas de Velmora'));
      expect(req.systemPrompt, contains('PERSONAGEM: Ana'));
      expect(req.userMessage, contains('A aventura começa'));
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [MessageRole.system, MessageRole.master]);
      expect(chat.messages.where((m) => m.role.visible), hasLength(1));
      chat.dispose();
    });

    test('operação de dano altera a ficha, grava cartão e pede nova narração',
        () async {
      provider.script.addAll([
        ['Uma viga cai.\n[[DANO: 1d4 | fisico]]'],
        ['Você se machuca.'],
      ]);
      final chat = await rpg();
      await chat.send('Passo sob a viga.');
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [
        MessageRole.user,
        MessageRole.master,
        MessageRole.event,
        MessageRole.master,
      ]);
      expect(saved[2].content, startsWith('Dano:'));
      // O resultado vai ao Mestre como fala do sistema.
      expect(provider.requests.last.userMessage, startsWith('[Sistema] Dano'));
      final fresh = (await chats.getSession(chat.sessionId!))!;
      expect(fresh.character!.hp, lessThan(fresh.character!.maxHp));
      expect(fresh.character!.turn, 1);
      chat.dispose();
    });

    test('combate persiste e inimigos sem dado válido não quebram a rodada',
        () async {
      provider.script.addAll([
        ['Um lobo ataca.\n[[INIMIGO: Lobo | 12 | 10 | 2 | 1d6 | fisico]]'],
      ]);
      final chat = await rpg();
      await chat.send('Entro na floresta.');
      final fresh = (await chats.getSession(chat.sessionId!))!;
      expect(fresh.combat!.enemies.single.name, 'Lobo');
      chat.dispose();
    });
  });

  group('rolagens do jogador', () {
    Future<ChatController> rpg({bool direct = false}) async {
      final hero = cinzasDeVelmora.createCharacter(
        cls: juramentado,
        name: 'Ana',
      );
      final s = await chats.createSession(
        title: 'Velmora',
        promptId: 'game_master_rpg',
        promptVersion: 2,
        worldId: cinzasDeVelmora.id,
        character: hero,
      );
      final chat = ChatController(
        repository: chats,
        runtime: runtime,
        images: images,
        sessionId: s.id,
      )..askImagePermission = (_) async => true;
      await chat.load();
      if (direct) await chat.setDirectMode(true);
      return chat;
    }

    test('teste vira cartão: nada rola nem narra até o jogador tocar',
        () async {
      provider.script.addAll([
        ['Há um rastro no chão.\n[[TESTE: Percepção | 12]]'],
        ['Você nota pegadas frescas.'],
      ]);
      final chat = await rpg();
      await chat.send('Examino o chão.');

      expect(provider.requests, hasLength(1));
      expect(chat.pendingRolls, hasLength(1));
      var saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [
        MessageRole.user,
        MessageRole.master,
        MessageRole.roll,
      ]);

      await chat.rollPending(chat.pendingRolls.single.id);
      expect(chat.pendingRolls, isEmpty);
      saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [
        MessageRole.user,
        MessageRole.master,
        MessageRole.event,
        MessageRole.master,
      ]);
      expect(provider.requests.last.userMessage, startsWith('[Sistema]'));
      chat.dispose();
    });

    test('rolagem ignorada some quando o jogador escreve outra coisa',
        () async {
      provider.script.addAll([
        ['Um estalo.\n[[TESTE: Furtividade | 15]]'],
        ['Silêncio.'],
      ]);
      final chat = await rpg();
      await chat.send('Escuto.');
      expect(chat.pendingRolls, hasLength(1));
      await chat.send('Na verdade, fico parado.');
      expect(chat.pendingRolls, isEmpty);
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.where((m) => m.role == MessageRole.roll), isEmpty);
      chat.dispose();
    });

    test('operação inválida não gera cartão nem nova mensagem do Mestre',
        () async {
      provider.script.addAll([
        ['Um lobo.\n[[INIMIGO: Lobo | PV muito | 10 | 2 | 1d6 | fisico]]'],
      ]);
      final chat = await rpg();
      await chat.send('Avanço.');
      final saved = await chats.recentMessages(chat.sessionId!);
      expect(saved.map((m) => m.role), [
        MessageRole.user,
        MessageRole.master,
        MessageRole.system,
      ]);
      expect(saved.last.content, contains('Não aplicado (INIMIGO)'));
      expect(provider.requests, hasLength(1));
      chat.dispose();
    });

    test('modo direto entra no prompt da mesa', () async {
      provider.script.add(['Sim.']);
      final chat = await rpg(direct: true);
      await chat.send('Oi.');
      expect(provider.requests.single.systemPrompt, contains('MODO DIRETO'));
      await chat.setDirectMode(false);
      provider.script.add(['Ok.']);
      await chat.send('De novo.');
      expect(
        provider.requests.last.systemPrompt,
        isNot(contains('MODO DIRETO')),
      );
      chat.dispose();
    });
  });

  group('contexto pequeno', () {
    test('prompt maior que a janela: erro claro, nada é enviado', () async {
      await runtime.updateSettings(
        const InferenceSettings(customContextTokens: 1024, maxOutputTokens: 768),
      );
      final chat = newChat();
      expect(await chat.send('oi'), isFalse);
      expect(chat.error, contains('Aumente o contexto'));
      expect(provider.requests, isEmpty);
      chat.dispose();
    });

    test('contexto abaixo de 4096 usa o prompt curto, sem imagem e fundo',
        () async {
      await runtime.updateSettings(
        const InferenceSettings(customContextTokens: 3000, maxOutputTokens: 256),
      );
      final chat = newChat();
      await chat.send('oi');
      expect(provider.requests.single.systemPrompt, isNot(contains('[[IMAGEM')));
      expect(provider.requests.single.systemPrompt, contains('MEMÓRIA'));
      chat.dispose();
    });
  });
}
