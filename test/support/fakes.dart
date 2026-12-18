import 'dart:async';
import 'dart:io';

import 'package:airpg/domain/ai/local_ai_provider.dart';
import 'package:airpg/domain/entities/ai_model.dart';
import 'package:airpg/domain/entities/device_resources.dart';
import 'package:airpg/domain/entities/inference_settings.dart';
import 'package:airpg/domain/entities/model_installation.dart';
import 'package:airpg/domain/repositories/model_repository.dart';
import 'package:airpg/domain/services/model_file_services.dart';

const testModel = AIModel(
  id: 'test-model',
  displayName: 'Modelo de teste',
  vendor: 'Teste',
  description: 'Modelo falso',
  format: '.litertlm',
  license: 'Apache 2.0',
  licenseUrl: 'https://example.invalid/license',
  sourcePageUrl: 'https://example.invalid/model',
  artifact: ModelArtifactInfo(
    repository: 'org/repo',
    revision: 'abc',
    path: 'model.litertlm',
    sizeBytes: 1000,
    sha256: 'expected-sha',
  ),
  runtimeId: 'fake',
  runtimeModelType: 'gemma4',
  defaultContextTokens: 4096,
);

class InMemoryModelRepository implements ModelRepository {
  final Map<String, ModelInstallation> rows = {};

  @override
  Future<List<ModelInstallation>> allInstallations() async =>
      rows.values.toList();

  @override
  Future<void> deleteInstallation(String modelId) async => rows.remove(modelId);

  @override
  Future<ModelInstallation?> getInstallation(String modelId) async =>
      rows[modelId];

  @override
  Future<void> saveInstallation(ModelInstallation installation) async =>
      rows[installation.modelId] = installation;
}

class InMemorySettingsRepository implements SettingsRepository {
  InferenceSettings settings = const InferenceSettings();
  String? selected;

  @override
  Future<InferenceSettings> loadInferenceSettings() async => settings;

  @override
  Future<void> saveInferenceSettings(InferenceSettings s) async => settings = s;

  @override
  Future<String?> selectedModelId() async => selected;

  @override
  Future<void> setSelectedModelId(String? modelId) async => selected = modelId;

  bool imageEnabled = true;

  @override
  Future<bool> imageGenerationEnabled() async => imageEnabled;

  @override
  Future<void> setImageGenerationEnabled(bool enabled) async =>
      imageEnabled = enabled;
}

/// Escreve [bytes] no arquivo parcial, respeitando o que já existe.
class FakeDownloader implements FileDownloader {
  FakeDownloader({this.bytesToWrite, this.failWith, this.stopAfter});

  final int? bytesToWrite;
  final DownloadException? failWith;

  /// Simula pausa depois de escrever este número de bytes.
  final int? stopAfter;
  int calls = 0;
  int discards = 0;
  PendingDownload? pending;

  @override
  Future<PendingDownload?> pendingFor(
    File partFile, {
    required int expectedTotalBytes,
  }) async => pending;

  @override
  Future<void> discard(File partFile) async {
    discards++;
    pending = null;
  }

  @override
  Future<void> download({
    required Uri uri,
    required File partFile,
    required int expectedTotalBytes,
    required Cancellation cancellation,
    void Function(DownloadProgress progress)? onProgress,
  }) async {
    calls++;
    await partFile.parent.create(recursive: true);
    final existing = await partFile.exists() ? await partFile.length() : 0;
    final target = stopAfter ?? bytesToWrite ?? expectedTotalBytes;
    if (target > existing) {
      await partFile.writeAsBytes(
        List<int>.filled(target - existing, 7),
        mode: FileMode.append,
      );
    }
    onProgress?.call(
      DownloadProgress(receivedBytes: target, totalBytes: expectedTotalBytes),
    );
    if (stopAfter != null) {
      cancellation.cancel();
      throw const DownloadException(DownloadErrorKind.cancelled, 'pausado');
    }
    if (failWith != null) throw failWith!;
  }
}

class FakeHasher implements FileHasher {
  FakeHasher(this.result);

  String result;
  int calls = 0;

  @override
  Future<String> sha256(
    File file, {
    void Function(double fraction)? onProgress,
  }) async {
    calls++;
    onProgress?.call(1);
    return result;
  }
}

class FakeDevice implements DeviceResources {
  FakeDevice({this.freeBytes = 1 << 40});

  int freeBytes;

  @override
  Future<void> excludeFromBackup(String path) async {}

  @override
  Future<MemoryInfo?> memory() async => const MemoryInfo(
    totalPhysicalBytes: 12 * 1000 * 1000 * 1000,
    availableBytes: 6 * 1000 * 1000 * 1000,
    lowMemory: false,
  );

  @override
  Future<StorageInfo?> storageFor(String path) async =>
      StorageInfo(freeBytes: freeBytes, totalBytes: 1 << 41);
}

/// Provider que responde com fragmentos pré-definidos.
class FakeProvider implements LocalAIProvider {
  FakeProvider({this.reply = const ['Olá, ', 'aventureiro.']});

  List<String> reply;
  final registered = <String>[];
  final unregistered = <String>[];
  final requests = <GenerationRequest>[];
  int loads = 0;
  bool _generating = false;
  bool _cancel = false;
  Completer<void>? gate;
  AiProviderException? failWith;

  final _states = StreamController<RuntimeState>.broadcast();
  RuntimeState _state = const RuntimeState.unloaded();

  void _emit(RuntimeState s) {
    _state = s;
    _states.add(s);
  }

  @override
  String get runtimeId => 'fake';

  @override
  InferenceCapabilities get capabilities => const InferenceCapabilities(
    streaming: true,
    cancellation: true,
    temperature: true,
    topK: true,
    topP: true,
    maxOutputTokens: true,
    contextTokenOptions: [2048, 4096],
    backends: [BackendPreference.auto],
  );

  @override
  RuntimeState get state => _state;

  @override
  Stream<RuntimeState> get stateChanges => _states.stream;

  @override
  Future<void> registerModelFile(AIModel model, String filePath) async =>
      registered.add(filePath);

  @override
  Future<void> unregisterModelFile(AIModel model, String filePath) async {
    await unload();
    unregistered.add(filePath);
  }

  @override
  Future<void> load(ModelLoadRequest request) async {
    loads++;
    _emit(
      RuntimeState(
        status: RuntimeStatus.ready,
        modelId: request.model.id,
        activeBackend: 'cpu',
        settings: request.settings,
      ),
    );
  }

  @override
  Future<void> unload() async => _emit(const RuntimeState.unloaded());

  @override
  Stream<GenerationEvent> generate(GenerationRequest request) async* {
    if (_generating) {
      throw const AiProviderException(AiErrorKind.busy, 'ocupado');
    }
    if (failWith != null) throw failWith!;
    _generating = true;
    _cancel = false;
    requests.add(request);
    try {
      for (var i = 0; i < reply.length; i++) {
        // O bloqueio vem depois do primeiro fragmento, como num modelo real
        // que já começou a responder.
        if (i > 0 && gate != null) await gate!.future;
        if (_cancel) break;
        yield GenerationChunk(reply[i]);
      }
      yield GenerationFinished(
        _cancel
            ? GenerationStopReason.cancelled
            : GenerationStopReason.completed,
      );
    } finally {
      _generating = false;
    }
  }

  @override
  Future<void> cancelGeneration() async => _cancel = true;

  @override
  Future<void> resetConversation() async {}

  @override
  Future<void> dispose() async => _states.close();
}
