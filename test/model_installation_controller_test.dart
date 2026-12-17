import 'dart:io';

import 'package:airpg/application/models/model_installation_controller.dart';
import 'package:airpg/domain/entities/model_installation.dart';
import 'package:airpg/domain/services/model_file_services.dart';
import 'package:airpg/domain/services/model_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  late Directory root;
  late ModelStorage storage;
  late InMemoryModelRepository repo;
  late FakeProvider provider;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('models');
    storage = ModelStorage(root);
    repo = InMemoryModelRepository();
    provider = FakeProvider();
  });
  tearDown(() => root.delete(recursive: true));

  /// Espera a instalação automática iniciada por `initialize()` terminar.
  Future<void> settle(ModelInstallationController c) async {
    for (var i = 0; i < 300; i++) {
      final s = c.installationOf(testModel).status;
      if (s == InstallStatus.installed || s == InstallStatus.error) return;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('a instalação automática não terminou');
  }

  ModelInstallationController make({
    FileDownloader? downloader,
    FileHasher? hasher,
    FakeDevice? device,
  }) => ModelInstallationController(
    catalog: const [testModel],
    repository: repo,
    storage: storage,
    downloader: downloader ?? FakeDownloader(),
    hasher: hasher ?? FakeHasher('expected-sha'),
    device: device ?? FakeDevice(),
    providers: {'fake': provider},
  );

  test('instala: baixa, verifica, renomeia e registra no runtime', () async {
    final c = make();
    await c.initialize();
    expect(c.installationOf(testModel).status, InstallStatus.notInstalled);

    await c.startInstall(testModel);

    final i = c.installationOf(testModel);
    expect(i.status, InstallStatus.installed);
    expect(i.verifiedSha256, 'expected-sha');
    expect(await storage.finalFile(testModel).exists(), isTrue);
    expect(await storage.partialFile(testModel).exists(), isFalse);
    expect(provider.registered, [storage.finalFile(testModel).path]);
    expect(repo.rows[testModel.id]!.status, InstallStatus.installed);
    expect(c.installedPathOf(testModel), storage.finalFile(testModel).path);
  });

  test('SHA-256 divergente: descarta o arquivo e não instala', () async {
    final c = make(hasher: FakeHasher('outro'));
    await c.initialize();
    await c.startInstall(testModel);
    final i = c.installationOf(testModel);
    expect(i.status, InstallStatus.error);
    expect(i.errorMessage, contains('integridade'));
    expect(await storage.partialFile(testModel).exists(), isFalse);
    expect(await storage.finalFile(testModel).exists(), isFalse);
    expect(provider.registered, isEmpty);
    expect(c.installedPathOf(testModel), isNull);
  });

  test('pausa mantém o parcial e retomar conclui', () async {
    final c1 = make(downloader: FakeDownloader(stopAfter: 400));
    await c1.initialize();
    await c1.startInstall(testModel);
    expect(c1.installationOf(testModel).status, InstallStatus.paused);
    expect(await storage.partialLength(testModel), 400);

    // Reabre o app: o estado pausado é reconstruído a partir do disco.
    final downloader = FakeDownloader();
    final c2 = make(downloader: downloader);
    await c2.initialize();
    expect(c2.installationOf(testModel).status, InstallStatus.paused);
    expect(c2.installationOf(testModel).downloadedBytes, 400);
    await c2.startInstall(testModel);
    expect(c2.installationOf(testModel).status, InstallStatus.installed);
    expect(await storage.finalFile(testModel).length(), 1000);
  });

  test('erro de rede vira estado de erro com o parcial preservado', () async {
    final c = make(
      downloader: FakeDownloader(
        bytesToWrite: 300,
        failWith: const DownloadException(
          DownloadErrorKind.network,
          'Sem conexão',
        ),
      ),
    );
    await c.initialize();
    await c.startInstall(testModel);
    final i = c.installationOf(testModel);
    expect(i.status, InstallStatus.error);
    expect(i.errorMessage, 'Sem conexão');
    expect(i.downloadedBytes, 300);
  });

  test('espaço insuficiente impede o download', () async {
    final downloader = FakeDownloader();
    final c = make(downloader: downloader, device: FakeDevice(freeBytes: 10));
    await c.initialize();
    final pre = await c.preflight(testModel);
    expect(pre.hasEnoughStorage, isFalse);
    await c.startInstall(testModel);
    expect(downloader.calls, 0);
    expect(c.installationOf(testModel).errorMessage, contains('Espaço'));
  });

  test('chamadas repetidas não iniciam downloads duplicados', () async {
    final downloader = FakeDownloader();
    final c = make(downloader: downloader);
    await c.initialize();
    await Future.wait([
      c.startInstall(testModel),
      c.startInstall(testModel),
      c.startInstall(testModel),
    ]);
    expect(downloader.calls, 1);
  });

  test(
    'arquivo com nome final sem verificação nunca conta como instalado',
    () async {
      await storage.ensureDirectory(testModel);
      await storage.finalFile(testModel).writeAsBytes(List.filled(1000, 1));
      final hasher = FakeHasher('expected-sha');
      final c = make(hasher: hasher);
      await c.initialize();
      expect(c.installationOf(testModel).status, InstallStatus.paused);
      expect(await storage.finalFile(testModel).exists(), isFalse);
      expect(await storage.partialLength(testModel), 1000);
      // O parcial completo é verificado sozinho ao abrir o app (o download
      // pode ter terminado em segundo plano) antes de ser aceito.
      await settle(c);
      expect(hasher.calls, 1);
      expect(c.installationOf(testModel).status, InstallStatus.installed);
    },
  );

  test('registro "instalado" com arquivo ausente é desfeito', () async {
    await repo.saveInstallation(
      const ModelInstallation(
        modelId: 'test-model',
        status: InstallStatus.installed,
        verifiedSha256: 'expected-sha',
      ),
    );
    final c = make();
    await c.initialize();
    expect(c.installationOf(testModel).status, InstallStatus.notInstalled);
    expect(c.installedPathOf(testModel), isNull);
  });

  test('remover apaga os arquivos, o registro e descarrega antes', () async {
    final c = make();
    var unloaded = false;
    c.beforeRemove = (_) async => unloaded = true;
    await c.initialize();
    await c.startInstall(testModel);
    await c.remove(testModel);
    expect(unloaded, isTrue);
    expect(await storage.directoryFor(testModel).exists(), isFalse);
    expect(repo.rows.containsKey(testModel.id), isFalse);
    expect(provider.unregistered, hasLength(1));
    expect(c.installationOf(testModel).status, InstallStatus.notInstalled);
  });

  group('download em segundo plano', () {
    test(
      'download nativo pausado aparece como pausado com o progresso',
      () async {
        final dl = FakeDownloader()
          ..pending = const PendingDownload(paused: true, receivedBytes: 400);
        final c = make(downloader: dl);
        await c.initialize();
        final i = c.installationOf(testModel);
        expect(i.status, InstallStatus.paused);
        expect(i.downloadedBytes, 400);
        expect(c.isJobActive(testModel), isFalse);
      },
    );

    test('download nativo em andamento é reatado ao abrir o app', () async {
      final dl = FakeDownloader()
        ..pending = const PendingDownload(paused: false, receivedBytes: 400);
      final c = make(downloader: dl);
      await c.initialize();
      await settle(c);
      expect(dl.calls, 1);
      expect(c.installationOf(testModel).status, InstallStatus.installed);
    });

    test('o espaço já baixado nativamente não é cobrado de novo', () async {
      final dl = FakeDownloader()
        ..pending = const PendingDownload(paused: true, receivedBytes: 1000);
      final c = make(downloader: dl);
      await c.initialize();
      final check = await c.preflight(testModel);
      expect(check.remainingBytes, 0);
    });

    test('cancelar e remover descartam o download nativo', () async {
      final dl = FakeDownloader()
        ..pending = const PendingDownload(paused: true, receivedBytes: 400);
      final c = make(downloader: dl);
      await c.initialize();
      await c.cancelAndDiscard(testModel);
      expect(dl.discards, 1);
      expect(c.installationOf(testModel).status, InstallStatus.notInstalled);
      await c.remove(testModel);
      expect(dl.discards, 2);
    });
  });

  test('progresso do download só atualiza a tela a cada 1,5 s', () async {
    final c = make(downloader: BurstDownloader());
    await c.initialize();
    final seen = <int>[];
    c.addListener(() {
      final b = c.installationOf(testModel).downloadedBytes;
      if (seen.isEmpty || seen.last != b) seen.add(b);
    });
    await c.startInstall(testModel);
    // Centenas de callbacks em milissegundos: só o primeiro chega à tela
    // (mais o valor final, ao concluir o download).
    final partials = seen.where((b) => b > 0 && b < 1000).toList();
    expect(partials.length, lessThanOrEqualTo(1));
  });
}

/// Dispara muitos callbacks de progresso seguidos, sem esperar.
class BurstDownloader extends FakeDownloader {
  @override
  Future<void> download({
    required Uri uri,
    required File partFile,
    required int expectedTotalBytes,
    required Cancellation cancellation,
    void Function(DownloadProgress progress)? onProgress,
  }) async {
    for (var i = 1; i <= 300; i++) {
      onProgress?.call(
        DownloadProgress(
          receivedBytes: i * 3,
          totalBytes: expectedTotalBytes,
          bytesPerSecond: 100,
        ),
      );
    }
    await super.download(
      uri: uri,
      partFile: partFile,
      expectedTotalBytes: expectedTotalBytes,
      cancellation: cancellation,
    );
  }
}
