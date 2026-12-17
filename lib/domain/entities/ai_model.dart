enum ModelKind { text, image }

/// Descritor de um modelo de IA local disponível no catálogo do aplicativo.
///
/// É independente do runtime: o campo [runtimeId] indica qual implementação de
/// `LocalAIProvider` sabe executar o arquivo, e [runtimeModelType] é uma chave
/// opaca que só esse provider interpreta.
class AIModel {
  const AIModel({
    required this.id,
    required this.displayName,
    required this.vendor,
    required this.description,
    required this.format,
    required this.license,
    required this.licenseUrl,
    required this.sourcePageUrl,
    required this.artifact,
    required this.runtimeId,
    required this.runtimeModelType,
    required this.defaultContextTokens,
    this.recommended = false,
    this.kind = ModelKind.text,
    this.minRecommendedRamGb,
    this.speedEstimate,
    this.comparison,
    this.caveat,
    this.maxContextTokens,
  });

  final String id;
  final String displayName;
  final String vendor;
  final String description;

  /// Formato do arquivo, por exemplo `.litertlm`.
  final String format;
  final String license;
  final String licenseUrl;

  /// Página pública da origem oficial (exibida ao usuário).
  final String sourcePageUrl;
  final ModelArtifactInfo artifact;
  final String runtimeId;
  final String runtimeModelType;

  /// Janela de contexto inicial sugerida (tokens).
  final int defaultContextTokens;
  final bool recommended;
  final ModelKind kind;

  /// RAM física mínima recomendada no aparelho, em GB. **Estimativa do
  /// projeto** (não medida em aparelho): a UI sempre a rotula como tal.
  final int? minRecommendedRamGb;

  /// Estimativa de velocidade relativa, em texto. Também é inferência.
  final String? speedEstimate;

  /// Descrição comparativa curta ("a mais X dos modelos, ideal para Y").
  final String? comparison;

  /// Aviso importante sobre o modelo (limitações conhecidas), se houver.
  final String? caveat;

  /// Teto de contexto suportado pelo arquivo, quando menor que o padrão.
  final int? maxContextTokens;

  bool get isText => kind == ModelKind.text;

  /// Margem de espaço livre exigida além do arquivo (temporários do runtime,
  /// caches de GPU e o banco de dados). Valor conservador escolhido pelo app,
  /// não medido no dispositivo.
  static const int storageSafetyMarginBytes = 1024 * 1024 * 1024; // 1 GiB

  int get estimatedRequiredBytes =>
      artifact.sizeBytes + storageSafetyMarginBytes;
}

/// Arquivo único que compõe o modelo, fixado em uma revisão da origem.
class ModelArtifactInfo {
  const ModelArtifactInfo({
    required this.repository,
    required this.revision,
    required this.path,
    required this.sizeBytes,
    required this.sha256,
  });

  /// Repositório de origem (`dono/nome` no Hugging Face).
  final String repository;

  /// Commit fixado: o download sempre usa exatamente esta revisão.
  final String revision;

  /// Caminho do arquivo dentro do repositório.
  final String path;
  final int sizeBytes;

  /// SHA-256 esperado, em hexadecimal minúsculo.
  final String sha256;

  /// Nome do arquivo final no armazenamento privado do app.
  String get fileName => path.split('/').last;

  Uri get downloadUri => Uri.parse(
    'https://huggingface.co/$repository/resolve/$revision/'
    '${path.split('/').map(Uri.encodeComponent).join('/')}',
  );
}
