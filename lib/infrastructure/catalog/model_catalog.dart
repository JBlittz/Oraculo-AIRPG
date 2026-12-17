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
    defaultContextTokens: 8192,
    // A página do modelo informa suporte a até 32k de contexto.
    maxContextTokens: 32768,
    recommended: true,
    minRecommendedRamGb: 8,
    speedEstimate:
        'Referência (1,0×). Nenhuma velocidade foi medida em aparelho.',
    comparison:
        'O equilíbrio dos 3 modelos de texto: qualidade e velocidade '
        'medianas, ideal para a maioria das campanhas.',
  );

  /// Variante mais leve (−29% de tamanho em relação ao E4B). Mesmo formato,
  /// mesma licença e mesma família: usa o mesmo caminho de execução.
  /// Dados conferidos com o catálogo do pacote `flutter_edge_ai_litertlm`.
  static const AIModel gemma4E2b = AIModel(
    id: 'gemma-4-e2b-it',
    displayName: 'Gemma 4 E2B Instruct',
    vendor: 'Google',
    description:
        'Versão menor do Gemma 4, da mesma família do E4B. Ocupa menos '
        'espaço e memória e responde mais rápido, com menos profundidade.',
    format: '.litertlm',
    license: 'Apache 2.0',
    licenseUrl: 'https://www.apache.org/licenses/LICENSE-2.0',
    sourcePageUrl:
        'https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm',
    artifact: ModelArtifactInfo(
      repository: 'litert-community/gemma-4-E2B-it-litert-lm',
      revision: 'b3ca0d2f076785a8f4b2219ddbd2bdb99954eae1',
      path: 'gemma-4-E2B-it.litertlm',
      sizeBytes: 2588147712,
      sha256:
          '181938105e0eefd105961417e8da75903eacda102c4fce9ce90f50b97139a63c',
    ),
    runtimeId: liteRtRuntime,
    runtimeModelType: 'gemma4',
    defaultContextTokens: 8192,
    // A página do modelo informa suporte a até 32k de contexto.
    maxContextTokens: 32768,
    minRecommendedRamGb: 6,
    speedEstimate:
        'Cerca de 1,4× a velocidade do E4B (proporção entre os tamanhos '
        'dos arquivos; não medido).',
    comparison:
        'O mais leve e rápido dos 3 modelos de texto, ideal para aparelhos '
        'com pouca RAM ou para economizar bateria; narrativa mais simples.',
  );

  /// Variante mais pesada (+34% de tamanho). Não é da família Gemma: o
  /// equivalente Gemma 3n E4B (4,92 GB) exige login e aceite de termos no
  /// Hugging Face, e o Gemma 4 12B é 70–88% maior que o E4B.
  ///
  /// Dados obtidos da API do Hugging Face (revisão, tamanho e `lfs.oid`).
  static const AIModel qwen3_8b = AIModel(
    id: 'qwen3-8b-int4',
    displayName: 'Qwen3 8B (INT4)',
    vendor: 'Alibaba / Qwen',
    description:
        'Modelo de 8 bilhões de parâmetros, o maior dos três. Família '
        'diferente do Gemma, convertida para LiteRT-LM pela litert-community.',
    format: '.litertlm',
    license: 'Apache 2.0',
    licenseUrl: 'https://www.apache.org/licenses/LICENSE-2.0',
    sourcePageUrl: 'https://huggingface.co/litert-community/Qwen3-8B',
    artifact: ModelArtifactInfo(
      repository: 'litert-community/Qwen3-8B',
      revision: '0c83ba17db1e6dab41d400da0f3bd8e86a690e81',
      path: 'qwen3_8b_mixed_int4.litertlm',
      sizeBytes: 4887412736,
      sha256:
          'cb4e6d0de4bbf6656d177812cf0c6a983967dedd17e7f88e84b901c3a9862a42',
    ),
    runtimeId: liteRtRuntime,
    runtimeModelType: 'qwen3',
    // A página do modelo lista contexto 2048 para este arquivo.
    defaultContextTokens: 2048,
    maxContextTokens: 2048,
    minRecommendedRamGb: 12,
    speedEstimate:
        'Cerca de 0,75× a velocidade do E4B (proporção entre os tamanhos '
        'dos arquivos; não medido).',
    comparison:
        'O mais pesado e capaz dos 3 modelos de texto, ideal para quem tem '
        'bastante RAM e aceita respostas mais lentas; janela de contexto '
        'menor (2048).',
    caveat:
        'Experimental: a página do modelo avisa que o modelo de conversa '
        'dos arquivos Qwen3 desta origem pode interpretar mensagens como '
        'vazias em versões recentes do LiteRT-LM, e o pacote que o app usa '
        'bloqueia o Qwen3 0.6B da mesma origem por esse motivo. Não foi '
        'testado em aparelho: se o Mestre responder fora do assunto, use '
        'outro modelo.',
  );

  /// Gerador de imagens (opcional). Origem: `concedo/sdxs-512-tinySDdistilled-GGUF`
  /// (SDXS-512 quantizado em Q8_0, 683 MB, licença OpenRAIL++).
  static const AIModel sdxs512 = AIModel(
    id: 'sdxs-512-q8',
    displayName: 'SDXS-512 (imagens)',
    vendor: 'IDKiro / akleine / concedo',
    description:
        'Gerador de imagens muito pequeno e rápido (512×512, 1 passo). '
        'Opcional: só é usado quando você pedir uma imagem.',
    format: '.gguf',
    license: 'OpenRAIL++',
    licenseUrl:
        'https://huggingface.co/spaces/CompVis/stable-diffusion-license',
    sourcePageUrl:
        'https://huggingface.co/concedo/sdxs-512-tinySDdistilled-GGUF',
    artifact: ModelArtifactInfo(
      repository: 'concedo/sdxs-512-tinySDdistilled-GGUF',
      revision: '3144d898d61492f8382ffcabec055733fc5b2a0e',
      path: 'sdxs-512-tinySDdistilled_Q8_0.gguf',
      sizeBytes: 682847200,
      sha256:
          '409ab23582ee074c6b9d5395784fc0741b0599fb9d138686c69087c71678eb6a',
    ),
    runtimeId: imageRuntime,
    runtimeModelType: 'sdxs',
    defaultContextTokens: 0,
    kind: ModelKind.image,
    minRecommendedRamGb: 6,
    speedEstimate:
        'Sem medição: o único gerador de imagens com medição publicada para '
        'a biblioteca usada é o SD-Turbo (~13 s/imagem em um Galaxy S24, CPU).',
    comparison:
        'O gerador de imagens mais leve que encontrei (cerca de 81% menor '
        'que o modelo de texto padrão), ideal para retratos simples.',
    caveat:
        'Não verificado: não sei se este arquivo roda sozinho na biblioteca '
        'de imagens do app, nem como a qualidade se compara. Nada foi '
        'testado em aparelho.',
  );

  static const String imageRuntime = 'sd-cpp';

  static const List<AIModel> textModels = [gemma4E2b, gemma4E4b, qwen3_8b];
  static const List<AIModel> imageModels = [sdxs512];

  static const List<AIModel> all = [...textModels, ...imageModels];

  static AIModel? byId(String? id) {
    for (final m in all) {
      if (m.id == id) return m;
    }
    return null;
  }
}
