import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../application/models/model_installation_controller.dart';
import '../application/runtime/model_runtime_controller.dart';
import '../domain/ai/local_ai_provider.dart';
import '../domain/repositories/chat_repository.dart';
import '../infrastructure/ai/gemma_litert_provider.dart';
import '../infrastructure/ai/stored_file_registrar.dart';
import '../infrastructure/catalog/model_catalog.dart';
import '../infrastructure/database/app_database.dart';
import '../infrastructure/download/background_file_downloader.dart';
import '../infrastructure/download/hugging_face_update_source.dart';
import '../infrastructure/download/sha256_verifier.dart';
import '../infrastructure/platform/device_resources_service.dart';
import '../infrastructure/repositories/drift_chat_repository.dart';
import '../infrastructure/repositories/drift_model_repository.dart';
import '../infrastructure/storage/model_storage_factory.dart';

/// Raiz de composição: o único lugar que conhece as implementações concretas.
class AppDependencies {
  AppDependencies._({
    required this.database,
    required this.chatRepository,
    required this.installations,
    required this.runtime,
    required this.providers,
  });

  final AppDatabase database;
  final ChatRepository chatRepository;
  final ModelInstallationController installations;
  final ModelRuntimeController runtime;
  final Map<String, LocalAIProvider> providers;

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
    await installations.initialize();
    await runtime.initialize();
    return AppDependencies._(
      database: db,
      chatRepository: DriftChatRepository(db),
      installations: installations,
      runtime: runtime,
      providers: providers,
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
