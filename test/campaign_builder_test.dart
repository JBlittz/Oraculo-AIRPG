import 'dart:io';

import 'package:airpg/application/campaign/campaign_builder.dart';
import 'package:airpg/application/campaign/campaign_request.dart';
import 'package:airpg/application/models/model_installation_controller.dart';
import 'package:airpg/application/runtime/model_runtime_controller.dart';
import 'package:airpg/domain/ai/local_ai_provider.dart';
import 'package:airpg/domain/entities/chat_session.dart';
import 'package:airpg/domain/services/model_storage.dart';
import 'package:airpg/infrastructure/database/app_database.dart';
import 'package:airpg/infrastructure/repositories/drift_chat_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

class _Scripted extends FakeProvider {
  final List<List<String>> script = [];

  @override
  Stream<GenerationEvent> generate(GenerationRequest request) {
    reply = script.isEmpty ? const [''] : script.removeAt(0);
    return super.generate(request);
  }
}

const _worldReply = '''
NOME: Terra de Sal
PREMISSA: um deserto de sal onde a água é moeda.
TOM: árido, tenso.
LOCAIS: Porto Seco; Poço Negro.
INICIO: Porto Seco, ao meio-dia.''';

const _classReply = '''
PV: 14
PM: 4
PERICIAS: sobrevivência +3, furtividade +2, atletismo +1, percepção +1
ARMA: Adaga de sal | 1d6 | fisico
ARMADURA: Manto de couro | 1''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;
  late DriftChatRepository chats;
  late _Scripted provider;
  late ModelRuntimeController runtime;
  late CampaignBuilder builder;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('builder');
    db = AppDatabase(NativeDatabase.memory());
    chats = DriftChatRepository(db);
    provider = _Scripted();
    final installs = ModelInstallationController(
      catalog: const [testModel],
      repository: InMemoryModelRepository(),
      storage: ModelStorage(Directory('${root.path}/models')..createSync()),
      downloader: FakeDownloader(),
      hasher: FakeHasher('expected-sha'),
      device: FakeDevice(),
      providers: {'fake': provider},
    );
    await installs.initialize();
    await installs.startInstall(testModel);
    runtime = ModelRuntimeController(
      providers: {'fake': provider},
      installations: installs,
      settingsRepository: InMemorySettingsRepository(),
    );
    await runtime.initialize();
    builder = CampaignBuilder(repository: chats, runtime: runtime);
  });

  tearDown(() async {
    runtime.dispose();
    await db.close();
    await root.delete(recursive: true);
  });

  Future<ChatSession> finished(String id) async {
    for (var i = 0; i < 200; i++) {
      final s = await chats.getSession(id);
      if (s != null && s.setupStatus != SetupStatus.creating) return s;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('a criação não terminou');
  }

  test(
    'Velmora: usa a classe pronta e só chama a IA para ajustar ao jogador',
    () async {
      provider.script.add([
        '- Ligar a cicatriz ao Juramento.\n- Um rival do passado.',
      ]);
      final id = await builder.start(
        const CampaignRequest(
          worldId: 'cinzas_de_velmora',
          name: 'Ana',
          classId: 'juramentado',
          className: 'Juramentado da Vigília',
          appearance: 'Cicatriz no rosto',
          background: 'Ex-guarda',
        ),
      );
      final s = await finished(id);
      expect(s.setupStatus, SetupStatus.ready);
      expect(s.character!.name, 'Ana');
      expect(s.worldDoc, isNull);
      expect(s.storyPlan, contains('Marcos para Juramentado da Vigília'));
      expect(s.storyPlan, contains('Ajustes ao personagem'));
      expect(s.storyPlan, contains('rival do passado'));
      expect(provider.requests, hasLength(1));
    },
  );

  test('mundo livre: IA cria o documento, a ficha e os ajustes', () async {
    provider.script.addAll([
      [_worldReply],
      [_classReply],
      ['- O deserto reage ao passado do herói.'],
    ]);
    final id = await builder.start(
      const CampaignRequest(
        worldId: 'livre',
        name: 'Kai',
        className: 'Andarilho do sal',
        customWorld: 'Um deserto de sal onde a água é moeda.',
        appearance: 'Magro',
        background: 'Órfão',
      ),
    );
    final s = await finished(id);
    expect(s.setupStatus, SetupStatus.ready);
    expect(s.worldDoc, contains('Terra de Sal'));
    expect(s.worldDoc, isNot(contains('[[')));
    expect(s.character!.className, 'Andarilho do sal');
    expect(s.storyPlan, contains('deserto reage'));
    expect(provider.requests, hasLength(3));
  });

  test('mundo livre: respostas inúteis caem em valores seguros', () async {
    provider.script.addAll([
      [''],
      ['lixo'],
      [''],
    ]);
    final id = await builder.start(
      const CampaignRequest(
        worldId: 'livre',
        name: 'Kai',
        className: 'Bardo',
        customWorld: 'Um reino de gelo e música antiga.',
      ),
    );
    final s = await finished(id);
    expect(s.setupStatus, SetupStatus.ready);
    expect(s.worldDoc, contains('reino de gelo'));
    expect(s.character, isNotNull);
  });

  test(
    'falha do modelo marca a campanha como falhou e permite tentar de novo',
    () async {
      provider.failWith = const AiProviderException(
        AiErrorKind.busy,
        'ocupado',
      );
      final id = await builder.start(
        const CampaignRequest(
          worldId: 'livre',
          name: 'Kai',
          className: 'Bardo',
          customWorld: 'Um reino de gelo.',
        ),
      );
      var s = await finished(id);
      expect(s.setupStatus, SetupStatus.failed);
      expect(s.setupError, isNotEmpty);

      provider.failWith = null;
      provider.script.addAll([
        [_worldReply],
        [_classReply],
        [''],
      ]);
      expect(await builder.retry(id), isTrue);
      s = await finished(id);
      expect(s.setupStatus, SetupStatus.ready);
    },
  );

  test('ao abrir o app, criações interrompidas viram falha', () async {
    final s = await chats.createSession(
      title: 'x',
      setupStatus: SetupStatus.creating,
      setupInput: '{}',
    );
    await builder.recover();
    expect((await chats.getSession(s.id))!.setupStatus, SetupStatus.failed);
  });
}
