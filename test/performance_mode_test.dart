import 'dart:io';

import 'package:airpg/application/models/model_installation_controller.dart';
import 'package:airpg/application/runtime/model_runtime_controller.dart';
import 'package:airpg/domain/entities/ai_model.dart';
import 'package:airpg/domain/entities/inference_settings.dart';
import 'package:airpg/domain/entities/model_installation.dart';
import 'package:airpg/domain/services/model_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('InferenceSettings / modo de desempenho', () {
    test('cada modo define o contexto', () {
      expect(
        const InferenceSettings(performanceMode: PerformanceMode.slow)
            .contextTokens,
        4096,
      );
      expect(const InferenceSettings().contextTokens, 8192);
      expect(
        const InferenceSettings(performanceMode: PerformanceMode.fast)
            .contextTokens,
        16384,
      );
    });

    test('contexto personalizado vale mais que o modo, com teto e mínimo', () {
      const custom = InferenceSettings(customContextTokens: 24000);
      expect(custom.contextTokens, 24000);
      expect(custom.copyWith(contextCap: () => 2048).contextTokens, 2048);
      expect(
        const InferenceSettings(customContextTokens: 10).contextTokens,
        InferenceSettings.minContextTokens,
      );
      final back = InferenceSettings.fromJson(custom.toJson());
      expect(back.customContextTokens, 24000);
      expect(
        custom.requiresReloadComparedTo(const InferenceSettings()),
        isTrue,
      );
    });

    test('o teto do modelo limita o contexto, mas não o aumenta', () {
      const fast = InferenceSettings(
        performanceMode: PerformanceMode.fast,
        contextCap: 2048,
      );
      expect(fast.contextTokens, 2048);
      const slow = InferenceSettings(
        performanceMode: PerformanceMode.slow,
        contextCap: 8192,
      );
      expect(slow.contextTokens, 4096);
    });

    test('trocar o modo exige recarregar; o teto não é salvo', () {
      const a = InferenceSettings();
      final b = a.copyWith(performanceMode: PerformanceMode.fast);
      expect(a.requiresReloadComparedTo(b), isTrue);
      final json = a.copyWith(contextCap: () => 2048).toJson();
      expect(json.containsKey('contextCap'), isFalse);
      final back = InferenceSettings.fromJson(b.toJson());
      expect(back.performanceMode, PerformanceMode.fast);
    });

    test('configuração antiga sem modo volta ao Normal', () {
      final s = InferenceSettings.fromJson({'contextTokens': 8192});
      expect(s.performanceMode, PerformanceMode.normal);
    });

    test('os tempos de descarga crescem de Lento para Rápido', () {
      expect(
        PerformanceMode.slow.idleTimeout < PerformanceMode.normal.idleTimeout,
        isTrue,
      );
      expect(
        PerformanceMode.normal.idleTimeout < PerformanceMode.fast.idleTimeout,
        isTrue,
      );
    });
  });

  group('seleção do Mestre', () {
    late Directory root;
    late InMemoryModelRepository repo;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('models');
      repo = InMemoryModelRepository();
    });
    tearDown(() => root.delete(recursive: true));

    AIModel textModel(String id, {int? cap}) => AIModel(
      id: id,
      displayName: id,
      vendor: 'x',
      description: 'x',
      format: '.litertlm',
      license: 'x',
      licenseUrl: 'x',
      sourcePageUrl: 'x',
      artifact: ModelArtifactInfo(
        repository: 'a/b',
        revision: 'r',
        path: '$id.litertlm',
        sizeBytes: 10,
        sha256: 's',
      ),
      runtimeId: 'fake',
      runtimeModelType: 'gemma4',
      defaultContextTokens: 4096,
      maxContextTokens: cap,
    );

    test('modelo de imagem instalado nunca vira o Mestre', () async {
      final image = AIModel(
        id: 'img',
        displayName: 'img',
        vendor: 'x',
        description: 'x',
        format: '.gguf',
        license: 'x',
        licenseUrl: 'x',
        sourcePageUrl: 'x',
        artifact: const ModelArtifactInfo(
          repository: 'a/b',
          revision: 'r',
          path: 'img.gguf',
          sizeBytes: 10,
          sha256: 's',
        ),
        runtimeId: 'fake',
        runtimeModelType: 'sdxs',
        defaultContextTokens: 0,
        kind: ModelKind.image,
      );
      final text = textModel('t1', cap: 2048);
      final storage = ModelStorage(root);
      for (final m in [image, text]) {
        await storage.ensureDirectory(m);
        await storage.finalFile(m).writeAsBytes(List.filled(10, 1));
        repo.rows[m.id] = ModelInstallation(
          modelId: m.id,
          status: InstallStatus.installed,
          verifiedSha256: 's',
          totalBytes: 10,
        );
      }
      final installs = ModelInstallationController(
        catalog: [image, text],
        repository: repo,
        storage: storage,
        downloader: FakeDownloader(),
        hasher: FakeHasher('s'),
        device: FakeDevice(),
        providers: {'fake': FakeProvider()},
      );
      await installs.initialize();
      expect(installs.installedModels.length, 2);
      expect(installs.installedTextModels.map((m) => m.id), ['t1']);

      final runtime = ModelRuntimeController(
        providers: {'fake': FakeProvider()},
        installations: installs,
        settingsRepository: InMemorySettingsRepository(),
      );
      await runtime.initialize();
      expect(runtime.selectedModel?.id, 't1');
      // O teto de contexto do modelo ativo vale mesmo no modo Rápido.
      await runtime.updateSettings(
        const InferenceSettings(performanceMode: PerformanceMode.fast),
      );
      expect(runtime.settings.contextTokens, 2048);
      runtime.dispose();
    });
  });
}
