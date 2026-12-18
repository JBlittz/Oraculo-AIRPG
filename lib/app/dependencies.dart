import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../application/campaign/campaign_builder.dart';
import '../application/images/image_service.dart';
import '../application/models/model_installation_controller.dart';
import '../application/runtime/model_runtime_controller.dart';
import '../domain/ai/local_ai_provider.dart';
import '../domain/repositories/chat_repository.dart';
import '../infrastructure/ai/gemma_litert_provider.dart';
import '../infrastructure/ai/llamadart_image_generator.dart';
import '../infrastructure/ai/stored_file_registrar.dart';
import '../infrastructure/catalog/model_catalog.dart';
import '../infrastructure/database/app_database.dart';
import '../infrastructure/download/background_file_downloader.dart';
import '../infrastructure/download/hugging_face_update_source.dart';
import '../infrastructure/download/sha256_verifier.dart';
import '../infrastructure/platform/device_resources_service.dart';
import '../infrastructure/repositories/drift_chat_repository.dart';
import '../infrastructure/repositories/drift_model_repository.dart';
import '../infrastructure/storage/file_image_storage.dart';
import '../infrastructure/storage/model_storage_factory.dart';

/// Raiz de composição: o único lugar que conhece as implementações concretas.
class AppDependencies {
  @visibleForTesting
  AppDependencies.assemble({
    required this.database,
    required this.chatRepository,
    required this.installations,
    required this.runtime,
    required this.images,
    required this.providers,
    required this.campaigns,
  });

  final AppDatabase database;
  final ChatRepository chatRepository;
  final ModelInstallationController installations;
  final ModelRuntimeController runtime;
  final ImageService images;
  final Map<String, LocalAIProvider> providers;
  final CampaignBuilder campaigns;

  static Future<AppDependencies> create() async {
    final db = AppDatabase();
    final storage = await createModelStorage();
    final providers = <String, LocalAIProvider>{
      GemmaLiteRtProvider.id: GemmaLiteRtProvider(),
    };
    final installations = ModelInstallationController(
      catalog: ModelCatalog.all,
      repository: DriftModelRepository(db),
      storage: storage,
      downloader: BackgroundFileDownloader(
        supportDirectory: await getApplicationSupportDirectory(),
      ),
      hasher: const IsolateSha256Hasher(),
      device: const PlatformDeviceResources(),
      providers: {
        ...providers,
        ModelCatalog.imageRuntime: const StoredFileRegistrar(
          ModelCatalog.imageRuntime,
        ),
      },
      updateSource: HuggingFaceUpdateSource(),
    );
    final runtime = ModelRuntimeController(
      providers: providers,
      installations: installations,
      settingsRepository: DriftSettingsRepository(db),
    );
    final chats = DriftChatRepository(db);
    final images = ImageService(
      model: ModelCatalog.sdxs512,
      installations: installations,
      settings: DriftSettingsRepository(db),
      generator: LlamadartImageGenerator(),
      storage: FileImageStorage(await getApplicationSupportDirectory()),
      chats: chats,
    );
    final campaigns = CampaignBuilder(repository: chats, runtime: runtime);
    await campaigns.recover();
    await installations.initialize();
    await runtime.initialize();
    await images.initialize();
    return AppDependencies.assemble(
      database: db,
      chatRepository: chats,
      installations: installations,
      runtime: runtime,
      images: images,
      providers: providers,
      campaigns: campaigns,
    );
  }
}

/// Disponibiliza as dependências para a árvore de widgets.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.deps, required super.child});

  final AppDependencies deps;

  static AppDependencies of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.deps;

  @override
  bool updateShouldNotify(AppScope oldWidget) => deps != oldWidget.deps;
}
