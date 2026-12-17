import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/services/model_storage.dart';

/// Cria o [ModelStorage] em `<Application Support>/models` (privado ao app;
/// no Android, `files/`, sem exigir permissão de armazenamento).
Future<ModelStorage> createModelStorage() async {
  final support = await getApplicationSupportDirectory();
  final root = Directory(p.join(support.path, 'models'));
  await root.create(recursive: true);
  return ModelStorage(root);
}
