import 'package:airpg/domain/entities/ai_model.dart';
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

  test('Gemma 4 E2B do catálogo do app confere com o do runtime', () {
    final ours = ModelCatalog.gemma4E2b.artifact;
    final theirs = LiteRtLmModels.gemma4E2bIt.generic.file;
    expect(ours.repository, theirs.repo);
    expect(ours.revision, theirs.revision);
    expect(ours.path, theirs.path);
    expect(ours.sizeBytes, theirs.sizeBytes);
    expect(ours.sha256, theirs.sha256);
    expect(ours.downloadUri.toString(), theirs.url);
  });

  test('tamanhos dos modelos de texto ficam nas faixas pedidas', () {
    final base = ModelCatalog.gemma4E4b.artifact.sizeBytes;
    final light = ModelCatalog.gemma4E2b.artifact.sizeBytes / base;
    final heavy = ModelCatalog.qwen3_8b.artifact.sizeBytes / base;
    expect(light, inInclusiveRange(0.50, 0.75)); // 25% a 50% menor
    expect(heavy, inInclusiveRange(1.25, 1.50)); // 25% a 50% maior
    final image = ModelCatalog.sdxs512.artifact.sizeBytes;
    expect(image, lessThan(base));
  });

  test('arquivo é .litertlm (texto) ou .gguf (imagem) e ids são únicos', () {
    for (final m in ModelCatalog.textModels) {
      expect(m.artifact.fileName, endsWith('.litertlm'));
      expect(m.kind, ModelKind.text);
    }
    for (final m in ModelCatalog.imageModels) {
      expect(m.artifact.fileName, endsWith('.gguf'));
      expect(m.kind, ModelKind.image);
    }
    final ids = ModelCatalog.all.map((m) => m.id).toSet();
    expect(ids.length, ModelCatalog.all.length);
  });
}
