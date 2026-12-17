import '../../domain/entities/ai_model.dart';

/// Catálogo de modelos oficiais. Adicionar um modelo novo é adicionar uma
/// entrada aqui (e, se for outro runtime, registrar seu `LocalAIProvider`).
///
/// Dados do Gemma 4 E4B: arquivo `gemma-4-E4B-it.litertlm` (variante
/// "generic", CPU+GPU) do repositório `litert-community/gemma-4-E4B-it-litert-lm`,
/// fixado no commit abaixo. Tamanho e SHA-256 conferem com o catálogo do
/// pacote `flutter_edge_ai_litertlm` 1.24.1 (teste em
/// `test/model_catalog_test.dart`). A variante `-gpu` (2,97 GB) exige a
/// biblioteca proprietária "GPU artisan" e não tem CPU de reserva, por isso
/// não é a escolhida.
abstract final class ModelCatalog {
  static const String liteRtRuntime = 'litert-lm';

  static const AIModel gemma4E4b = AIModel(
    id: 'gemma-4-e4b-it',
    displayName: 'Gemma 4 E4B Instruct',
    vendor: 'Google',
    description:
        'Modelo de linguagem aberto do Google, otimizado para LiteRT-LM e '
        'executado inteiramente no aparelho. Recomendado como Mestre padrão.',
    format: '.litertlm',
    license: 'Apache 2.0',
    licenseUrl: 'https://www.apache.org/licenses/LICENSE-2.0',
    sourcePageUrl:
        'https://huggingface.co/litert-community/gemma-4-E4B-it-litert-lm',
    artifact: ModelArtifactInfo(
      repository: 'litert-community/gemma-4-E4B-it-litert-lm',
      revision: '2eee7ac325f20eb8c9ac1d0e972f7c84663062da',
      path: 'gemma-4-E4B-it.litertlm',
      sizeBytes: 3659530240,
      sha256:
          '0b2a8980ce155fd97673d8e820b4d29d9c7d99b8fa6806f425d969b145bd52e0',
    ),
    runtimeId: liteRtRuntime,
    runtimeModelType: 'gemma4',
    defaultContextTokens: 4096,
    recommended: true,
  );

  static const List<AIModel> all = [gemma4E4b];

  static AIModel? byId(String? id) {
    for (final m in all) {
      if (m.id == id) return m;
    }
    return null;
  }
}
