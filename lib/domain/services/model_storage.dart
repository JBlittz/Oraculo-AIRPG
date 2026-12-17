import 'dart:io';

import 'package:path/path.dart' as p;

import '../entities/ai_model.dart';

/// Caminhos dos arquivos de modelo, dentro de [root] (diretório privado do
/// app, separado do banco de dados das conversas).
///
/// Arquivos em download usam a extensão `.part`, que nenhum runtime reconhece
/// como modelo; o arquivo só recebe o nome final depois de verificado.
class ModelStorage {
  ModelStorage(this.root);

  final Directory root;

  Directory directoryFor(AIModel model) =>
      Directory(p.join(root.path, _safe(model.id)));

  File finalFile(AIModel model) =>
      File(p.join(directoryFor(model).path, model.artifact.fileName));

  File partialFile(AIModel model) => File('${finalFile(model).path}.part');

  Future<void> ensureDirectory(AIModel model) =>
      directoryFor(model).create(recursive: true);

  Future<int> partialLength(AIModel model) async {
    final f = partialFile(model);
    return await f.exists() ? f.length() : 0;
  }

  /// Apaga tudo do modelo (arquivo final, parcial e sobras).
  Future<void> deleteAll(AIModel model) async {
    final dir = directoryFor(model);
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  Future<int> usedBytes(AIModel model) async {
    final dir = directoryFor(model);
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (e is File) total += await e.length();
    }
    return total;
  }

  static String _safe(String id) =>
      id.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
}
