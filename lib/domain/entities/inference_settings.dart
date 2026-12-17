enum BackendPreference {
  /// GPU, com queda para CPU se a GPU não puder ser usada.
  auto,
  cpu;

  String get label => switch (this) {
    auto => 'Automático (GPU, depois CPU)',
    cpu => 'Somente CPU',
  };
}

/// Perfil de uso de recursos do aparelho, escolhido em Configurações.
///
/// O app muda apenas duas coisas: o tamanho da janela de contexto e por
/// quanto tempo o modelo fica na memória sem uso. Os efeitos em CPU, RAM,
/// temperatura e bateria descritos na interface são estimativas do projeto
/// (não medidas em aparelho).
enum PerformanceMode {
  slow(
    label: 'Lento',
    contextTokens: 4096,
    idleTimeout: Duration(minutes: 2),
    backgroundTimeout: Duration(seconds: 30),
  ),
  normal(
    label: 'Normal',
    contextTokens: 8192,
    idleTimeout: Duration(minutes: 10),
    backgroundTimeout: Duration(minutes: 3),
  ),
  fast(
    label: 'Rápido',
    contextTokens: 16384,
    idleTimeout: Duration(minutes: 30),
    backgroundTimeout: Duration(minutes: 10),
  );

  const PerformanceMode({
    required this.label,
    required this.contextTokens,
    required this.idleTimeout,
    required this.backgroundTimeout,
  });

  final String label;

  /// Janela de contexto padrão do modo (tokens): prompt + histórico +
  /// resposta. O usuário pode sobrescrevê-la (`customContextTokens`).
  final int contextTokens;

  /// Tempo sem uso até descarregar o modelo da memória.
  final Duration idleTimeout;

  /// Tempo com o app em segundo plano até descarregar o modelo.
  final Duration backgroundTimeout;
}

/// Parâmetros de inferência escolhidos pelo usuário. Valores nulos significam
/// "usar o padrão do modelo/runtime". Nem todo runtime aceita todos os campos:
/// consulte `InferenceCapabilities` antes de exibi-los.
class InferenceSettings {
  const InferenceSettings({
    this.temperature,
    this.topK,
    this.topP,
    this.maxOutputTokens = defaultMaxOutputTokens,
    this.performanceMode = PerformanceMode.normal,
    this.customContextTokens,
    this.contextCap,
    this.backend = BackendPreference.auto,
  });

  /// Menor janela de contexto aceita (o runtime eleva valores menores).
  static const int minContextTokens = 1024;

  static const int defaultMaxOutputTokens = 768;

  final double? temperature;
  final int? topK;
  final double? topP;
  final int maxOutputTokens;
  final PerformanceMode performanceMode;

  /// Janela de contexto escolhida pelo usuário; nula = padrão do modo.
  final int? customContextTokens;

  /// Teto de contexto do modelo ativo (ex.: 2048 no Qwen3 8B). Não é salvo:
  /// o controlador de runtime o preenche a cada leitura.
  final int? contextCap;
  final BackendPreference backend;

  /// Janela de contexto efetiva: a personalizada (ou a do modo), limitada
  /// pelo teto do modelo e nunca abaixo de [minContextTokens].
  int get contextTokens {
    final wanted = customContextTokens ?? performanceMode.contextTokens;
    final cap = contextCap;
    final limited = cap != null && cap < wanted ? cap : wanted;
    return limited < minContextTokens ? minContextTokens : limited;
  }

  /// Campos que exigem recarregar o modelo quando mudam.
  bool requiresReloadComparedTo(InferenceSettings other) =>
      contextTokens != other.contextTokens || backend != other.backend;

  InferenceSettings copyWith({
    double? Function()? temperature,
    int? Function()? topK,
    double? Function()? topP,
    int? maxOutputTokens,
    PerformanceMode? performanceMode,
    int? Function()? customContextTokens,
    int? Function()? contextCap,
    BackendPreference? backend,
  }) => InferenceSettings(
    temperature: temperature != null ? temperature() : this.temperature,
    topK: topK != null ? topK() : this.topK,
    topP: topP != null ? topP() : this.topP,
    maxOutputTokens: maxOutputTokens ?? this.maxOutputTokens,
    performanceMode: performanceMode ?? this.performanceMode,
    customContextTokens: customContextTokens != null
        ? customContextTokens()
        : this.customContextTokens,
    contextCap: contextCap != null ? contextCap() : this.contextCap,
    backend: backend ?? this.backend,
  );

  Map<String, Object?> toJson() => {
    'temperature': temperature,
    'topK': topK,
    'topP': topP,
    'maxOutputTokens': maxOutputTokens,
    'performanceMode': performanceMode.name,
    'customContextTokens': customContextTokens,
    'backend': backend.name,
  };

  factory InferenceSettings.fromJson(Map<String, Object?> json) =>
      InferenceSettings(
        temperature: (json['temperature'] as num?)?.toDouble(),
        topK: json['topK'] as int?,
        topP: (json['topP'] as num?)?.toDouble(),
        maxOutputTokens:
            (json['maxOutputTokens'] as int?) ?? defaultMaxOutputTokens,
        performanceMode: PerformanceMode.values.firstWhere(
          (m) => m.name == json['performanceMode'],
          orElse: () => PerformanceMode.normal,
        ),
        customContextTokens: json['customContextTokens'] as int?,
        backend: BackendPreference.values.firstWhere(
          (b) => b.name == json['backend'],
          orElse: () => BackendPreference.auto,
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is InferenceSettings &&
      other.temperature == temperature &&
      other.topK == topK &&
      other.topP == topP &&
      other.maxOutputTokens == maxOutputTokens &&
      other.performanceMode == performanceMode &&
      other.customContextTokens == customContextTokens &&
      other.contextCap == contextCap &&
      other.backend == backend;

  @override
  int get hashCode => Object.hash(
    temperature,
    topK,
    topP,
    maxOutputTokens,
    performanceMode,
    customContextTokens,
    contextCap,
    backend,
  );
}
