import 'dart:convert';
import 'dart:io';

import 'package:airpg/infrastructure/download/sha256_verifier.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calcula o SHA-256 em isolate e reporta progresso até 1', () async {
    final dir = await Directory.systemTemp.createTemp('hash');
    final f = File('${dir.path}/x.bin');
    final bytes = utf8.encode('Cinzas de Velmora' * 50000);
    await f.writeAsBytes(bytes);
    final progress = <double>[];
    final digest = await const IsolateSha256Hasher().sha256(
      f,
      onProgress: progress.add,
    );
    expect(digest, sha256.convert(bytes).toString());
    expect(progress.last, 1.0);
    await dir.delete(recursive: true);
  });
}
