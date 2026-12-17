import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../domain/ai/local_ai_provider.dart';
import '../../domain/entities/ai_model.dart';
import '../../domain/entities/device_resources.dart';
import '../../domain/entities/model_installation.dart';
import '../../domain/repositories/model_repository.dart';
import '../../domain/services/model_file_services.dart';
import '../../domain/services/model_storage.dart';

/// Resultado da checagem feita antes de iniciar um download.
class DownloadPreflight {
  const DownloadPreflight({
    required this.model,
    required this.remainingBytes,
    required this.requiredFreeBytes,
    this.storage,
    this.memory,
  });

  final AIModel model;

  /// Bytes que ainda faltam baixar (descontando um download parcial).
  final int remainingBytes;

  /// Espaço livre exigido: o que falta baixar + margem de segurança.
  final int requiredFreeBytes;

  /// Nulo quando a plataforma não informou o espaço livre.
  final StorageInfo? storage;
  final MemoryInfo? memory;

  bool get storageKnown => storage != null;

  bool get hasEnoughStorage =>
      storage == null || storage!.freeBytes >= requiredFreeBytes;
}

/// Casos de uso de instalação/remoção de modelos e o estado observável de
/// cada um. Garante que:
/// - só existe um download por modelo;
/// - o arquivo só ganha o nome final depois de verificado por SHA-256;
/// - o estado sobrevive ao fechamento do app (o download vira "pausado").
class ModelInstallationController extends ChangeNotifier {
  ModelInstallationController({
    required this._catalog,
    required this._repository,
    required this._storage,
    required this._downloader,
    required this._hasher,
    required this._device,
    required this._providers,
    this._updateSource,
  });

  final List<AIModel> _catalog;
  final ModelRepository _repository;
  final ModelStorage _storage;
  final FileDownloader _downloader;
  final FileHasher _hasher;
  final DeviceResources _device;
  final Map<String, ModelFileRegistrar> _providers;
  final ModelUpdateSource? _updateSource;

  final Map<String, ModelInstallation> _installs = {};
  final Map<String, Cancellation> _jobs = {};
  final Map<String, double?> _speed = {};
  final Map<String, DateTime> _lastPersist = {};
  final Map<String, DateTime> _lastProgressUi = {};

  /// Intervalo mínimo entre atualizações visíveis de progresso, velocidade e
  /// tempo restante durante o download.
  static const Duration progressInterval = Duration(milliseconds: 1500);

  /// Modelos cujo download seguiu em segundo plano e deve ser reatado.
  final Set<String> _resumeOnLaunch = {};

  /// Chamado antes de remover um modelo, para descarregá-lo da memória.
  Future<void> Function(AIModel model)? beforeRemove;

  List<AIModel> get catalog => List.unmodifiable(_catalog);

  ModelInstallation installationOf(AIModel model) =>
      _installs[model.id] ?? ModelInstallation.none(model.id);

  double? downloadSpeedOf(AIModel model) => _speed[model.id];

  bool isJobActive(AIModel model) => _jobs.containsKey(model.id);

  List<AIModel> get installedModels => [
    for (final m in _catalog)
      if (installationOf(m).isInstalled) m,
  ];

  /// Modelos de texto instalados (os que podem ser o Mestre).
  List<AIModel> get installedTextModels => [
    for (final m in installedModels)
      if (m.isText) m,
  ];

  /// Caminho do arquivo verificado, ou nulo se o modelo não está instalado.
  String? installedPathOf(AIModel model) {
    final i = installationOf(model);
    return i.isInstalled ? i.filePath : null;
  }

  Future<int> usedBytesOf(AIModel model) => _storage.usedBytes(model);

  Future<PendingDownload?> _pending(AIModel model) => _downloader.pendingFor(
    _storage.partialFile(model),
    expectedTotalBytes: model.artifact.sizeBytes,
  );

  /// Bytes já baixados: o arquivo parcial em disco ou o progresso de um
  /// download nativo em segundo plano (que só vira arquivo ao terminar).
  Future<int> _partialBytes(AIModel model) async {
    final onDisk = await _storage.partialLength(model);
    final pending = await _pending(model);
    final native = pending?.receivedBytes ?? 0;
    return onDisk > native ? onDisk : native;
  }

  Future<StorageInfo?> storageInfo() => _device.storageFor(_storage.root.path);

  Future<MemoryInfo?> memoryInfo() => _device.memory();

  // ---------------------------------------------------------------------------
  // Inicialização: reconcilia banco de dados e arquivos em disco.

  Future<void> initialize() async {
    for (final model in _catalog) {
      _installs[model.id] = await _reconcile(model);
    }
    notifyListeners();
    for (final model in _catalog) {
      final i = installationOf(model);
      // Instalações que pararam entre a verificação e o registro.
      if (i.status == InstallStatus.installing && i.verifiedSha256 != null) {
        unawaited(_resumeInstalling(model));
        continue;
      }
      // Downloads que seguiram em segundo plano com o app fechado: reata o
      // que ainda corre e verifica o que já terminou.
      if (_resumeOnLaunch.contains(model.id)) {
        unawaited(startInstall(model));
      }
    }
  }

  Future<ModelInstallation> _reconcile(AIModel model) async {
    final rec = await _repository.getInstallation(model.id);
    final finalFile = _storage.finalFile(model);
    final partFile = _storage.partialFile(model);
    final expected = model.artifact.sizeBytes;
    final finalExists = await finalFile.exists();
    final finalSize = finalExists ? await finalFile.length() : -1;

    if (rec != null && rec.status == InstallStatus.installed) {
      if (finalSize == expected &&
          rec.verifiedSha256 == model.artifact.sha256) {
        return rec.copyWith(filePath: () => finalFile.path);
      }
      final reset = ModelInstallation(
        modelId: model.id,
        status: InstallStatus.notInstalled,
        totalBytes: expected,
        errorMessage:
            'O arquivo do modelo não foi encontrado ou está incompleto. '
            'Instale novamente.',
        updatedAt: DateTime.now(),
      );
      await _repository.saveInstallation(reset);
      return reset;
    }

    // Verificado, mas o registro no runtime não terminou.
    if (rec != null &&
        rec.status == InstallStatus.installing &&
        rec.verifiedSha256 == model.artifact.sha256) {
      if (finalSize == expected) return rec;
      if (await partFile.exists() && await partFile.length() == expected) {
        await partFile.rename(finalFile.path);
        return rec;
      }
    }

    // Um arquivo com nome final sem verificação registrada nunca é aceito:
    // volta a ser parcial e será verificado de novo.
    if (finalExists) {
      if (await partFile.exists()) await partFile.delete();
      await finalFile.rename(partFile.path);
    }
    final pending = await _pending(model);
    final onDisk = await _storage.partialLength(model);
    final partial = pending != null && pending.receivedBytes > onDisk
        ? pending.receivedBytes
        : onDisk;
    // Em andamento no sistema, ou já completo mas ainda não verificado.
    if ((pending != null && !pending.paused) ||
        (onDisk == expected && onDisk > 0)) {
      _resumeOnLaunch.add(model.id);
    }
    final ModelInstallation result;
    if (partial > 0) {
      result = ModelInstallation(
        modelId: model.id,
        status: InstallStatus.paused,
        downloadedBytes: partial,
        totalBytes: expected,
        errorMessage: rec?.status == InstallStatus.error
            ? rec?.errorMessage
            : null,
        updatedAt: DateTime.now(),
      );
    } else {
      result = ModelInstallation(
        modelId: model.id,
        status: InstallStatus.notInstalled,
        totalBytes: expected,
        updatedAt: DateTime.now(),
      );
    }
    await _repository.saveInstallation(result);
    return result;
  }

  // ---------------------------------------------------------------------------
  // Download

  Future<DownloadPreflight> preflight(AIModel model) async {
    final partial = await _partialBytes(model);
    final remaining = (model.artifact.sizeBytes - partial).clamp(
      0,
      model.artifact.sizeBytes,
    );
    return DownloadPreflight(
      model: model,
      remainingBytes: remaining,
      requiredFreeBytes: remaining + AIModel.storageSafetyMarginBytes,
      storage: await storageInfo(),
      memory: await memoryInfo(),
    );
  }

  /// Inicia ou retoma a instalação. Só deve ser chamado após confirmação do
  /// usuário. Chamadas repetidas enquanto houver um job ativo são ignoradas.
  Future<void> startInstall(AIModel model) async {
    if (_jobs.containsKey(model.id)) return;
    final current = installationOf(model);
    if (current.isInstalled) return;

    final check = await preflight(model);
    if (_jobs.containsKey(model.id)) return; // corrida durante o preflight
    if (!check.hasEnoughStorage) {
      await _update(
        model,
        current.copyWith(
          status: current.downloadedBytes > 0
              ? InstallStatus.paused
              : InstallStatus.notInstalled,
          errorMessage: () =>
              'Espaço insuficiente: são necessários cerca de '
              '${_gb(check.requiredFreeBytes)} livres.',
        ),
        persist: true,
      );
      return;
    }

    final cancellation = Cancellation();
    _jobs[model.id] = cancellation;
    try {
      await _update(
        model,
        current.copyWith(
          status: InstallStatus.queued,
          totalBytes: model.artifact.sizeBytes,
          errorMessage: () => null,
        ),
        persist: true,
      );
      await _runJob(model, cancellation);
    } finally {
      _jobs.remove(model.id);
      _speed.remove(model.id);
      _lastProgressUi.remove(model.id);
      notifyListeners();
    }
  }

  Future<void> _runJob(AIModel model, Cancellation cancellation) async {
    final part = _storage.partialFile(model);
    final expected = model.artifact.sizeBytes;
    try {
      await _storage.ensureDirectory(model);

      // 1. Download (pulado se o parcial já está completo).
      await _update(
        model,
        installationOf(model).copyWith(
          status: InstallStatus.downloading,
          downloadedBytes: await _partialBytes(model),
        ),
        persist: true,
      );
      await _downloader.download(
        uri: model.artifact.downloadUri,
        partFile: part,
        expectedTotalBytes: expected,
        cancellation: cancellation,
        onProgress: (p) {
          // Atualiza a tela (e a velocidade) só a cada 1,5 s.
          final now = DateTime.now();
          final last = _lastProgressUi[model.id];
          if (last != null && now.difference(last) < progressInterval) return;
          _lastProgressUi[model.id] = now;
          _speed[model.id] = p.bytesPerSecond;
          unawaited(
            _update(
              model,
              installationOf(model).copyWith(downloadedBytes: p.receivedBytes),
              persist: _shouldPersist(model.id),
            ),
          );
        },
      );
      if (cancellation.isCancelled) throw _paused;

      // 2. Verificação de integridade.
      _speed.remove(model.id);
      await _update(
        model,
        installationOf(model).copyWith(
          status: InstallStatus.verifying,
          downloadedBytes: expected,
          verifyProgress: () => 0,
        ),
        persist: true,
      );
      final digest = await _hasher.sha256(
        part,
        onProgress: (f) => _update(
          model,
          installationOf(model).copyWith(verifyProgress: () => f),
        ),
      );
      if (digest != model.artifact.sha256) {
        await part.delete();
        await _downloader.discard(part);
        await _update(
          model,
          ModelInstallation(
            modelId: model.id,
            status: InstallStatus.error,
            totalBytes: expected,
            errorMessage:
                'O arquivo baixado não passou na verificação de integridade '
                '(SHA-256 diferente) e foi descartado. Tente baixar de novo.',
            updatedAt: DateTime.now(),
          ),
          persist: true,
        );
        return;
      }

      // 3. Registro: a verificação fica gravada ANTES de o arquivo ganhar o
      // nome final, para que uma interrupção aqui seja recuperável.
      await _update(
        model,
        installationOf(model).copyWith(
          status: InstallStatus.installing,
          verifiedSha256: () => digest,
          revision: () => model.artifact.revision,
          verifyProgress: () => null,
        ),
        persist: true,
      );
      final finalFile = _storage.finalFile(model);
      if (await finalFile.exists()) await finalFile.delete();
      await part.rename(finalFile.path);
      await _completeInstall(model, finalFile);
    } on DownloadException catch (e) {
      final partial = await _partialBytes(model);
      if (e.kind == DownloadErrorKind.cancelled || cancellation.isCancelled) {
        await _update(
          model,
          installationOf(model).copyWith(
            status: partial > 0
                ? InstallStatus.paused
                : InstallStatus.notInstalled,
            downloadedBytes: partial,
            errorMessage: () => null,
            verifyProgress: () => null,
          ),
          persist: true,
        );
        return;
      }
      if (e.kind == DownloadErrorKind.sizeMismatch) {
        // Parcial inutilizável: descarta.
        if (await part.exists()) await part.delete();
        await _downloader.discard(part);
      }
      await _update(
        model,
        installationOf(model).copyWith(
          status: InstallStatus.error,
          downloadedBytes: await _partialBytes(model),
          errorMessage: () => e.message,
          verifyProgress: () => null,
        ),
        persist: true,
      );
    } on FileSystemException catch (e) {
      await _update(
        model,
        installationOf(model).copyWith(
          status: InstallStatus.error,
          errorMessage: () => e.osError?.errorCode == 28
              ? 'O armazenamento ficou cheio. Libere espaço e tente de novo.'
              : 'Não foi possível gravar o arquivo do modelo.',
          verifyProgress: () => null,
        ),
        persist: true,
      );
    } catch (e, s) {
      debugPrint('Falha na instalação de ${model.id}: $e\n$s');
      await _update(
        model,
        installationOf(model).copyWith(
          status: InstallStatus.error,
          errorMessage: () => 'Falha inesperada na instalação: $e',
          verifyProgress: () => null,
        ),
        persist: true,
      );
    }
  }

  static const _paused = DownloadException(
    DownloadErrorKind.cancelled,
    'Download pausado.',
  );

  Future<void> _resumeInstalling(AIModel model) async {
    if (_jobs.containsKey(model.id)) return;
    final c = Cancellation();
    _jobs[model.id] = c;
    try {
      await _completeInstall(model, _storage.finalFile(model));
    } catch (e) {
      await _update(
        model,
        installationOf(model).copyWith(
          status: InstallStatus.error,
          errorMessage: () => 'Não foi possível concluir a instalação: $e',
        ),
        persist: true,
      );
    } finally {
      _jobs.remove(model.id);
      notifyListeners();
    }
  }

  Future<void> _completeInstall(AIModel model, File finalFile) async {
    await _device.excludeFromBackup(finalFile.path);
    final provider = _providers[model.runtimeId];
    if (provider == null) {
      throw StateError('Nenhum runtime registrado para ${model.runtimeId}.');
    }
    await provider.registerModelFile(model, finalFile.path);
    final now = DateTime.now();
    await _update(
      model,
      installationOf(model).copyWith(
        status: InstallStatus.installed,
        downloadedBytes: model.artifact.sizeBytes,
        totalBytes: model.artifact.sizeBytes,
        filePath: () => finalFile.path,
        installedAt: () => now,
        errorMessage: () => null,
        verifyProgress: () => null,
      ),
      persist: true,
    );
  }

  /// Pausa o download, mantendo o arquivo parcial para retomar depois.
  void pause(AIModel model) => _jobs[model.id]?.cancel();

  /// Cancela e apaga o que foi baixado.
  Future<void> cancelAndDiscard(AIModel model) async {
    final job = _jobs[model.id];
    if (job != null) {
      job.cancel();
      while (_jobs.containsKey(model.id)) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
    if (installationOf(model).isInstalled) return;
    await _downloader.discard(_storage.partialFile(model));
    await _storage.deleteAll(model);
    await _update(
      model,
      ModelInstallation(
        modelId: model.id,
        status: InstallStatus.notInstalled,
        totalBytes: model.artifact.sizeBytes,
        updatedAt: DateTime.now(),
      ),
      persist: true,
    );
  }

  /// Remove o modelo e libera o espaço. As conversas não são afetadas.
  Future<void> remove(AIModel model) async {
    if (_jobs.containsKey(model.id)) {
      await cancelAndDiscard(model);
    }
    await beforeRemove?.call(model);
    final path = installationOf(model).filePath;
    final provider = _providers[model.runtimeId];
    if (provider != null && path != null) {
      await provider.unregisterModelFile(model, path);
    }
    await _downloader.discard(_storage.partialFile(model));
    await _storage.deleteAll(model);
    await _repository.deleteInstallation(model.id);
    _installs[model.id] = ModelInstallation(
      modelId: model.id,
      status: InstallStatus.notInstalled,
      totalBytes: model.artifact.sizeBytes,
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Atualizações

  /// Consulta a origem. Retorna [UpdateCheckResult.unknown] sem internet.
  Future<UpdateCheckResult> checkForUpdate(AIModel model) async {
    final source = _updateSource;
    if (source == null) return UpdateCheckResult.unknown;
    final result = await source.check(model);
    _installs[model.id] = installationOf(model)
        .copyWith(updateAvailable: result == UpdateCheckResult.updateAvailable);
    notifyListeners();
    return result;
  }

  // ---------------------------------------------------------------------------

  bool _shouldPersist(String modelId) {
    final now = DateTime.now();
    final last = _lastPersist[modelId];
    if (last == null || now.difference(last) > const Duration(seconds: 3)) {
      _lastPersist[modelId] = now;
      return true;
    }
    return false;
  }

  Future<void> _update(
    AIModel model,
    ModelInstallation next, {
    bool persist = false,
  }) async {
    final value = next.copyWith(updatedAt: DateTime.now());
    _installs[model.id] = value;
    notifyListeners();
    if (persist) await _repository.saveInstallation(value);
  }

  static String _gb(int bytes) =>
      '${(bytes / 1e9).toStringAsFixed(2).replaceAll('.', ',')} GB';
}
