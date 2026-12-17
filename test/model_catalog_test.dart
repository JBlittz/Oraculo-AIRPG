import 'package:airpg/infrastructure/catalog/model_catalog.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Gemma 4 E4B do catálogo do app confere com o do runtime', () {
    final ours = ModelCatalog.gemma4E4b.artifact;
    final theirs = LiteRtLmModels.gemma4E4bIt.generic.file;
    expect(ours.repository, theirs.repo);
    expect(ours.revision, theirs.revision);
    expect(ours.path, theirs.path);
    expect(ours.sizeBytes, theirs.sizeBytes);
    expect(ours.sha256, theirs.sha256);
    expect(ours.downloadUri.toString(), theirs.url);
  });

  test('arquivo é .litertlm e ids são únicos', () {
    for (final m in ModelCatalog.all) {
      expect(m.artifact.fileName, endsWith('.litertlm'));
    }
    final ids = ModelCatalog.all.map((m) => m.id).toSet();
    expect(ids.length, ModelCatalog.all.length);
  });
}
