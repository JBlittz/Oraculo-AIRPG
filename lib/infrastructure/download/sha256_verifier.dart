import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart' as crypto;

import '../../domain/services/model_file_services.dart';

/// Calcula o SHA-256 de um arquivo grande em um isolate separado, para não
/// travar a interface. [onProgress] recebe frações entre 0 e 1.
class IsolateSha256Hasher implements FileHasher {
  const IsolateSha256Hasher();

  @override
  Future<String> sha256(
    File file, {
    void Function(double fraction)? onProgress,
  }) async {
    final port = ReceivePort();
    final total = await file.length();
    final sub = port.listen((message) {
      if (message is int && total > 0) onProgress?.call(message / total);
    });
    try {
      final digest = await _hashInIsolate(file.path, port.sendPort);
      onProgress?.call(1);
      return digest;
    } finally {
      await sub.cancel();
      port.close();
    }
  }

  /// Isolada em função estática de propósito: o closure de `Isolate.run`
  /// captura o contexto inteiro onde nasce. Se fosse criado em [sha256], levaria
  /// junto o `onProgress` (e, por ele, o controlador e seus `Timer`s), que não
  /// podem ser enviados a outro isolate.
  static Future<String> _hashInIsolate(String path, SendPort progress) =>
      Isolate.run(() => _hash(path, progress));

  static Future<String> _hash(String path, SendPort progress) async {
    final sink = _DigestSink();
    final input = crypto.sha256.startChunkedConversion(sink);
    var read = 0;
    var lastReport = 0;
    await for (final chunk in File(path).openRead()) {
      input.add(chunk);
      read += chunk.length;
      if (read - lastReport >= 32 * 1024 * 1024) {
        progress.send(read);
        lastReport = read;
      }
    }
    input.close();
    progress.send(read);
    return sink.value.toString();
  }
}

class _DigestSink implements Sink<crypto.Digest> {
  late crypto.Digest value;

  @override
  void add(crypto.Digest data) => value = data;

  @override
  void close() {}
}
