import 'dart:io';

import '../entities/ai_model.dart';
import '../entities/device_resources.dart';

class DownloadProgress {
  const DownloadProgress({
    required this.receivedBytes,
    required this.totalBytes,
    this.bytesPerSecond,
  });

  final int receivedBytes;
  final int totalBytes;
  final double? bytesPerSecond;
}

enum DownloadErrorKind {
  cancelled,
  network,
  timeout,
  http,
  sizeMismatch,
  storageFull,
  fileSystem,
}

class DownloadException implements Exception {
  const DownloadException(this.kind, this.message, [this.cause]);

  final DownloadErrorKind kind;

  /// Mensagem compreensível, em português.
  final String message;
  final Object? cause;

  @override
  String toString() => 'DownloadException($kind): $message';
}

/// Sinal de cancelamento independente da biblioteca HTTP.
class Cancellation {
  bool _cancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  void onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
  }
}

/// Download nativo que sobrevive ao fechamento do app e ainda não terminou.
class PendingDownload {
  const PendingDownload({required this.paused, required this.receivedBytes});

  /// `true` se está pausado; `false` se em andamento (ou na fila).
  final bool paused;
  final int receivedBytes;
}

abstract interface class FileDownloader {
  /// Baixa [uri] para [partFile], retomando o que já existir quando possível.
  /// Lança [DownloadException].
  Future<void> download({
    required Uri uri,
    required File partFile,
    required int expectedTotalBytes,
    required Cancellation cancellation,
    void Function(DownloadProgress progress)? onProgress,
  });

  /// Download pendente (em andamento ou pausado) associado a [partFile]
  /// que não aparece como arquivo parcial no disco; nulo se não há nenhum.
  /// Implementações que escrevem direto no [partFile] retornam nulo.
  Future<PendingDownload?> pendingFor(
    File partFile, {
    required int expectedTotalBytes,
  });

  /// Cancela e esquece qualquer download associado a [partFile]
  /// (não apaga o arquivo parcial em si).
  Future<void> discard(File partFile);
}

abstract interface class FileHasher {
  /// SHA-256 em hexadecimal minúsculo.
  Future<String> sha256(
    File file, {
    void Function(double fraction)? onProgress,
  });
}

abstract interface class DeviceResources {
  Future<StorageInfo?> storageFor(String path);
  Future<MemoryInfo?> memory();
  Future<void> excludeFromBackup(String path);
}

enum UpdateCheckResult { upToDate, updateAvailable, unknown }

abstract interface class ModelUpdateSource {
  Future<UpdateCheckResult> check(AIModel model);
}
