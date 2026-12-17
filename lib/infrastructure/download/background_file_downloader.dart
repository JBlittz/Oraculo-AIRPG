import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../domain/services/model_file_services.dart';

/// Download que continua com o app em segundo plano (e depois de fechado),
/// usando o `background_downloader` (WorkManager/serviço em primeiro plano
/// no Android, `URLSession` em segundo plano no iOS) com notificação de
/// progresso.
///
/// Diferença em relação ao download com Dio: enquanto baixa, o arquivo fica em
/// um temporário da biblioteca; ele só aparece em [download]'s `partFile` ao
/// terminar. Por isso o estado intermediário é consultado em [pendingFor].
///
/// [Não verificado em aparelho] A retomada depois que o sistema mata o app, a
/// pausa (depende de o servidor aceitar `Range`/ETag) e a notificação só podem
/// ser confirmadas em um aparelho Android real.
class BackgroundFileDownloader implements FileDownloader {
  BackgroundFileDownloader({required this._supportDirectory});

  /// Raiz usada pela biblioteca (`getApplicationSupportDirectory`).
  final Directory _supportDirectory;

  static const _group = 'oraculo-models';
  Future<void>? _starting;

  /// Pausas confirmadas nesta execução (o banco da biblioteca pode atrasar).
  final Map<String, int> _pausedBytes = {};

  bd.FileDownloader get _bd => bd.FileDownloader();

  /// Prepara a biblioteca uma única vez: serviço em primeiro plano no Android,
  /// rastreamento no banco e recuperação de tarefas mortas pelo sistema.
  Future<void> ensureStarted() => _starting ??= _start();

  Future<void> _start() async {
    try {
      await _bd.configure(
        androidConfig: [(bd.Config.runInForeground, bd.Config.always)],
      );
      await _bd.start(autoCleanDatabase: true);
    } catch (e, s) {
      _starting = null;
      debugPrint('Falha ao iniciar o downloader em segundo plano: $e\n$s');
      rethrow;
    }
  }

  /// Pede a permissão de notificações (Android 13+). A negativa não impede o
  /// download, só a notificação.
  Future<bool> requestNotificationPermission() async {
    try {
      final status = await _bd.permissions.status(
        bd.PermissionType.notifications,
      );
      if (status == bd.PermissionStatus.granted) return true;
      final asked = await _bd.permissions.request(
        bd.PermissionType.notifications,
      );
      return asked == bd.PermissionStatus.granted;
    } catch (_) {
      return false;
    }
  }

  String _taskId(File partFile) =>
      'oraculo-${p.basename(partFile.parent.path)}';

  bd.DownloadTask _taskFor(Uri uri, File partFile, String title) {
    final relative = p.relative(
      partFile.parent.path,
      from: _supportDirectory.path,
    );
    return bd.DownloadTask(
      taskId: _taskId(partFile),
      url: uri.toString(),
      filename: p.basename(partFile.path),
      directory: relative,
      baseDirectory: bd.BaseDirectory.applicationSupport,
      group: _group,
      updates: bd.Updates.statusAndProgress,
      retries: 3,
      allowPause: true,
      displayName: title,
      transferHints: {bd.TransferHint.userInitiated, bd.TransferHint.largeFile},
      notificationConfig: bd.TaskNotificationConfig(
        taskOrGroup: null,
        running: bd.TaskNotification(
          'Baixando {displayName}',
          '{progress} • {networkSpeed} • {timeRemaining}',
        ),
        complete: bd.TaskNotification(
          'Download concluído',
          '{displayName} será verificado ao abrir o Oráculo.',
        ),
        error: bd.TaskNotification(
          'Falha no download',
          '{displayName}: abra o Oráculo para tentar de novo.',
        ),
        paused: bd.TaskNotification('Download pausado', '{displayName}'),
        progressBar: true,
      ),
    );
  }

  Future<void> _forget(String taskId) async {
    _bd.transfers.remove(taskId);
    await _bd.database.deleteRecordWithId(taskId);
  }

  @override
  Future<void> download({
    required Uri uri,
    required File partFile,
    required int expectedTotalBytes,
    required Cancellation cancellation,
    void Function(DownloadProgress progress)? onProgress,
  }) async {
    if (cancellation.isCancelled) throw _cancelled;
    // Já terminou em uma execução anterior.
    if (await partFile.exists() &&
        await partFile.length() == expectedTotalBytes) {
      return;
    }
    try {
      await ensureStarted();
      await requestNotificationPermission();
    } catch (e) {
      throw DownloadException(
        DownloadErrorKind.fileSystem,
        'Não foi possível iniciar o download em segundo plano.',
        e,
      );
    }

    final taskId = _taskId(partFile);
    _pausedBytes.remove(taskId);
    final task = _taskFor(
      uri,
      partFile,
      p.basename(partFile.parent.path).replaceAll('-', ' '),
    );

    bd.Transfer transfer = await _bd.transfers.getOrStart(task);
    if (transfer.status == bd.TaskStatus.complete) {
      // Registro antigo: o arquivo já foi checado acima e não existe/difere.
      await _forget(taskId);
      transfer = await _bd.transfers.start(task);
    } else if (transfer.status == bd.TaskStatus.paused) {
      if (!await transfer.resume()) {
        await transfer.cancel();
        await _forget(taskId);
        transfer = await _bd.transfers.start(task);
      }
    }

    final finished = Completer<void>();
    void checkStatus() {
      final s = transfer.status;
      if (finished.isCompleted) return;
      if (s.isFinalState || (s == bd.TaskStatus.paused)) {
        finished.complete();
      }
    }

    void reportProgress() {
      final fraction = transfer.progress;
      if (fraction == null || onProgress == null) return;
      final speedMb = transfer.networkSpeed;
      // A biblioteca reporta MB/s (ou -1 se desconhecido).
      final bps = speedMb > 0 ? speedMb * 1000 * 1000 : null;
      onProgress(
        DownloadProgress(
          receivedBytes: (fraction.clamp(0.0, 1.0) * expectedTotalBytes)
              .round(),
          totalBytes: expectedTotalBytes,
          bytesPerSecond: bps,
        ),
      );
    }

    transfer.statusNotifier.addListener(checkStatus);
    transfer.progressNotifier.addListener(reportProgress);
    cancellation.onCancel(() {
      unawaited(() async {
        // Se o servidor não permitir pausa, cancela (perde o progresso).
        if (!await transfer.pause()) await transfer.cancel();
      }());
    });
    checkStatus();
    reportProgress();
    try {
      await finished.future;
    } finally {
      transfer.statusNotifier.removeListener(checkStatus);
      transfer.progressNotifier.removeListener(reportProgress);
    }

    final status = transfer.status;
    if (status == bd.TaskStatus.paused) {
      _pausedBytes[taskId] =
          ((transfer.progress ?? 0).clamp(0.0, 1.0) * expectedTotalBytes)
              .round();
      throw _cancelled;
    }
    _pausedBytes.remove(taskId);
    final exception = transfer.exception;
    await _forget(taskId);
    switch (status) {
      case bd.TaskStatus.complete:
        if (!await partFile.exists() ||
            await partFile.length() != expectedTotalBytes) {
          final got = await partFile.exists() ? await partFile.length() : 0;
          if (await partFile.exists()) await partFile.delete();
          throw DownloadException(
            DownloadErrorKind.sizeMismatch,
            'O arquivo baixado tem tamanho inesperado ($got de '
            '$expectedTotalBytes bytes) e foi descartado.',
          );
        }
        return;
      case bd.TaskStatus.canceled:
        throw _cancelled;
      case bd.TaskStatus.notFound:
        throw const DownloadException(
          DownloadErrorKind.http,
          'A origem não encontrou o arquivo do modelo (404).',
        );
      default:
        throw _mapFailure(exception);
    }
  }

  static const _cancelled = DownloadException(
    DownloadErrorKind.cancelled,
    'Download pausado.',
  );

  static DownloadException _mapFailure(bd.TaskException? e) {
    if (e is bd.TaskHttpException) {
      final code = e.httpResponseCode;
      return DownloadException(DownloadErrorKind.http, switch (code) {
        401 || 403 =>
          'A origem recusou o acesso ao modelo (HTTP $code). Ele pode '
              'exigir login ou aceite de termos.',
        404 => 'A origem não encontrou o arquivo do modelo (404).',
        _ => 'A origem respondeu com erro HTTP $code.',
      }, e);
    }
    if (e is bd.TaskFileSystemException) {
      return DownloadException(
        DownloadErrorKind.fileSystem,
        'Não foi possível gravar o arquivo do modelo (o armazenamento pode '
        'estar cheio).',
        e,
      );
    }
    return DownloadException(
      DownloadErrorKind.network,
      'A conexão falhou durante o download. Verifique a internet e retome.',
      e,
    );
  }

  @override
  Future<PendingDownload?> pendingFor(
    File partFile, {
    required int expectedTotalBytes,
  }) async {
    try {
      final knownPause = _pausedBytes[_taskId(partFile)];
      if (knownPause != null) {
        return PendingDownload(paused: true, receivedBytes: knownPause);
      }
      await ensureStarted();
      final record = await _bd.database.recordForId(_taskId(partFile));
      if (record == null) return null;
      final s = record.status;
      final paused = s == bd.TaskStatus.paused;
      final active =
          s == bd.TaskStatus.enqueued ||
          s == bd.TaskStatus.running ||
          s == bd.TaskStatus.waitingToRetry;
      if (!paused && !active) return null;
      final fraction = record.progress >= 0 && record.progress <= 1
          ? record.progress
          : 0.0;
      return PendingDownload(
        paused: paused,
        receivedBytes: (fraction * expectedTotalBytes).round(),
      );
    } catch (e) {
      debugPrint('Falha ao consultar o download pendente: $e');
      return null;
    }
  }

  @override
  Future<void> discard(File partFile) async {
    try {
      await ensureStarted();
      final id = _taskId(partFile);
      _pausedBytes.remove(id);
      await _bd.cancelTaskWithId(id);
      await _forget(id);
    } catch (e) {
      debugPrint('Falha ao descartar o download: $e');
    }
  }
}
