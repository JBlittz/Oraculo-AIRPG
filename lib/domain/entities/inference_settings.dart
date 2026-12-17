enum BackendPreference {
  /// GPU, com queda para CPU se a GPU não puder ser usada.
  auto,
  cpu;

  String get label => switch (this) {
    auto => 'Automático (GPU, depois CPU)',
    cpu => 'Somente CPU',
  };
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
    this.contextTokens = defaultContextTokens,
    this.backend = BackendPreference.auto,
  });

  static const int defaultMaxOutputTokens = 768;

  /// Janela moderada para o início dos testes (prompt + histórico + resposta).
  static const int defaultContextTokens = 4096;

  final double? temperature;
  final int? topK;
  final double? topP;
  final int maxOutputTokens;
  final int contextTokens;
  final BackendPreference backend;

  /// Campos que exigem recarregar o modelo quando mudam.
  bool requiresReloadComparedTo(InferenceSettings other) =>
      contextTokens != other.contextTokens || backend != other.backend;

  InferenceSettings copyWith({
    double? Function()? temperature,
    int? Function()? topK,
    double? Function()? topP,
    int? maxOutputTokens,
    int? contextTokens,
    BackendPreference? backend,
  }) => InferenceSettings(
    temperature: temperature != null ? temperature() : this.temperature,
    topK: topK != null ? topK() : this.topK,
    topP: topP != null ? topP() : this.topP,
    maxOutputTokens: maxOutputTokens ?? this.maxOutputTokens,
    contextTokens: contextTokens ?? this.contextTokens,
    backend: backend ?? this.backend,
  );

  Map<String, Object?> toJson() => {
    'temperature': temperature,
    'topK': topK,
    'topP': topP,
    'maxOutputTokens': maxOutputTokens,
    'contextTokens': contextTokens,
    'backend': backend.name,
  };

  factory InferenceSettings.fromJson(Map<String, Object?> json) =>
      InferenceSettings(
        temperature: (json['temperature'] as num?)?.toDouble(),
        topK: json['topK'] as int?,
        topP: (json['topP'] as num?)?.toDouble(),
        maxOutputTokens:
            (json['maxOutputTokens'] as int?) ?? defaultMaxOutputTokens,
        contextTokens: (json['contextTokens'] as int?) ?? defaultContextTokens,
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
      other.contextTokens == contextTokens &&
      other.backend == backend;

  @override
  int get hashCode => Object.hash(
    temperature,
    topK,
    topP,
    maxOutputTokens,
    contextTokens,
    backend,
  );
}
