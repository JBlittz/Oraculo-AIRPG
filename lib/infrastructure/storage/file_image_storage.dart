import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../domain/services/image_storage.dart';

/// Imagens em `<pasta>/images/<campanha>/<id>.png`, no armazenamento privado
/// do app (fora do backup, como os modelos).
class FileImageStorage implements ImageStorage {
  FileImageStorage(Directory root) : _root = root.path;

  final String _root;

  @override
  Future<String> save(
    String sessionId,
    String imageId,
    Uint8List bytes,
  ) async {
    final name = p.join('images', sessionId, '$imageId.png');
    final file = File(pathOf(name));
    await file.parent.create(recursive: true);
    // Escreve num temporário e renomeia: nunca deixa um PNG pela metade.
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(file.path);
    return name;
  }

  @override
  String pathOf(String fileName) => p.join(_root, fileName);

  @override
  Future<void> delete(String fileName) async {
    final file = File(pathOf(fileName));
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    final dir = Directory(p.join(_root, 'images', sessionId));
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
