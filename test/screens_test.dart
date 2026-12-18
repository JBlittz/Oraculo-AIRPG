import 'dart:io';
import 'dart:typed_data';

import 'package:airpg/app/theme.dart';
import 'package:airpg/app/dependencies.dart';
import 'package:airpg/application/campaign/campaign_builder.dart';
import 'package:airpg/application/images/image_service.dart';
import 'package:airpg/application/models/model_installation_controller.dart';
import 'package:airpg/application/runtime/model_runtime_controller.dart';
import 'package:airpg/domain/ai/image_generator.dart';
import 'package:airpg/domain/entities/background_spec.dart';
import 'package:airpg/domain/entities/campaign_image.dart';
import 'package:airpg/domain/entities/chat_message.dart';
import 'package:airpg/domain/services/model_storage.dart';
import 'package:airpg/engine/world.dart';
import 'package:airpg/infrastructure/catalog/model_catalog.dart';
import 'package:airpg/infrastructure/database/app_database.dart';
import 'package:airpg/infrastructure/repositories/drift_chat_repository.dart';
import 'package:airpg/infrastructure/storage/file_image_storage.dart';
import 'package:airpg/presentation/chat/chat_page.dart';
import 'package:airpg/presentation/models/models_page.dart';
import 'package:airpg/presentation/rpg/new_campaign_page.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

class _Gen implements ImageGenerator {
  @override
  Future<Uint8List> generate({
    required String modelPath,
    required String prompt,
    int? seed,
    void Function(double? fraction)? onProgress,
  }) async => Uint8List.fromList([0]);

  @override
  Future<void> cancel() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;
  late DriftChatRepository chats;
  late AppDependencies deps;
  late ImageService images;
  late FileImageStorage storage;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('screens');
    db = AppDatabase(NativeDatabase.memory());
    chats = DriftChatRepository(db);
    final provider = FakeProvider();
    final installs = ModelInstallationController(
      catalog: const [testModel],
      repository: InMemoryModelRepository(),
      storage: ModelStorage(Directory('${root.path}/m')..createSync()),
      downloader: FakeDownloader(),
      hasher: FakeHasher('expected-sha'),
      device: FakeDevice(),
      providers: {'fake': provider},
    );
    await installs.initialize();
    await installs.startInstall(testModel);
    final settings = InMemorySettingsRepository();
    final runtime = ModelRuntimeController(
      providers: {'fake': provider},
      installations: installs,
      settingsRepository: settings,
    );
    await runtime.initialize();
    storage = FileImageStorage(Directory('${root.path}/d')..createSync());
    images = ImageService(
      model: ModelCatalog.sdxs512,
      installations: installs,
      settings: settings,
      generator: _Gen(),
      storage: storage,
      chats: chats,
    );
    await images.initialize();
    deps = AppDependencies.assemble(
      database: db,
      chatRepository: chats,
      installations: installs,
      runtime: runtime,
      images: images,
      providers: {'fake': provider},
      campaigns: CampaignBuilder(repository: chats, runtime: runtime),
    );
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppScope(
        deps: deps,
        child: Builder(
          builder: (context) => MaterialApp(theme: buildAppTheme(), home: home),
        ),
      ),
    );
  }

  testWidgets('nova aventura: mundos prontos e livre pedem os campos certos', (
    tester,
  ) async {
    await pumpApp(tester, const NewCampaignPage());
    tester.view.physicalSize = const Size(1080, 7000);
    await tester.pump();
    expect(find.text('Aventura livre'), findsOneWidget);
    expect(find.text('Ecos de Neon'), findsOneWidget);

    await tester.tap(find.text('Cinzas de Velmora'));
    await tester.pump();
    expect(find.text('Classe', skipOffstage: false), findsOneWidget);

    await tester.tap(find.text('Ecos de Neon'));
    await tester.pump();
    expect(
      find.text('Mercenário cibernético', skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(find.text('Aventura livre'));
    await tester.pump();
    expect(find.text('Mundo', skipOffstage: false), findsOneWidget);
    expect(find.text('Classe', skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('configurações terminam com copyright, licença e link do GitHub',
      (tester) async {
    await pumpApp(tester, const ModelsPage());
    await tester.pump();
    final link = find.text('Código-fonte e contribuições no GitHub');
    await tester.scrollUntilVisible(link, 300);
    expect(link, findsOneWidget);
    expect(find.textContaining("João Vitor Sant'ana"), findsOneWidget);
    expect(find.textContaining('GPL-3.0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chat com fundo, imagem, cartão de rolagem e anel de contexto', (
    tester,
  ) async {
    late String sessionId;
    await tester.runAsync(() async {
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
      sessionId = s.id;
      await chats.saveBackground(
        s.id,
        BackgroundSpec.parse('#0b1020 | #ffaa00 | chama, lua, castelo'),
      );
      Future<void> add(int i, MessageRole role, String text) =>
          chats.addMessage(
            ChatMessage(
              id: 'm$i',
              sessionId: s.id,
              role: role,
              content: text,
              createdAt: DateTime(2026, 1, 1).add(Duration(seconds: i)),
            ),
          );
      await add(1, MessageRole.system, 'oculta');
      await add(2, MessageRole.master, 'A taverna fede a fumaça.');
      await add(3, MessageRole.user, 'Ataco o lobo.');
      await add(4, MessageRole.event, 'Ataque: 15 +3 = 18 — sucesso');
      final file = await storage.save(s.id, 'img1', Uint8List.fromList([0]));
      await chats.addImage(
        CampaignImage(
          id: 'img1',
          sessionId: s.id,
          fileName: file,
          kind: ImageKind.place,
          prompt: 'x',
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      await add(5, MessageRole.image, 'img1');
    });
    await pumpApp(tester, ChatPage(sessionId: sessionId));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Velmora'), findsOneWidget);
    expect(find.text('A taverna fede a fumaça.'), findsOneWidget);
    expect(find.textContaining('Ataque: 15'), findsOneWidget);
    expect(find.text('oculta'), findsNothing);
    expect(tester.takeException(), isNull);

    // Menu no nome da campanha.
    await tester.tap(find.text('Velmora'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Mudar cor'), findsOneWidget);
    expect(find.text('Travar cor'), findsOneWidget);
    expect(find.text('Ficha'), findsOneWidget);
    await tester.tap(find.text('Ficha'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Perícias'), findsOneWidget);
    expect(find.textContaining('PV'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
