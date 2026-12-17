/// Estados possíveis de um modelo no dispositivo.
enum InstallStatus {
  notInstalled,
  queued,
  downloading,
  paused,
  verifying,
  installing,
  installed,
  error;

  bool get isBusy =>
      this == queued ||
      this == downloading ||
      this == verifying ||
      this == installing;

  String get label => switch (this) {
    notInstalled => 'Não instalado',
    queued => 'Aguardando download',
    downloading => 'Baixando',
    paused => 'Download pausado',
    verifying => 'Verificando integridade',
    installing => 'Instalando',
    installed => 'Instalado',
    error => 'Erro',
  };
}

/// Registro persistido do estado de instalação de um modelo.
class ModelInstallation {
  const ModelInstallation({
    required this.modelId,
    required this.status,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.filePath,
    this.verifiedSha256,
    this.revision,
    this.errorMessage,
    this.installedAt,
    this.updatedAt,
    this.updateAvailable = false,
    this.verifyProgress,
  });

  factory ModelInstallation.none(String modelId) =>
      ModelInstallation(modelId: modelId, status: InstallStatus.notInstalled);

  final String modelId;
  final InstallStatus status;
  final int downloadedBytes;
  final int totalBytes;

  /// Caminho do arquivo final. Só é preenchido após a verificação.
  final String? filePath;
  final String? verifiedSha256;
  final String? revision;
  final String? errorMessage;
  final DateTime? installedAt;
  final DateTime? updatedAt;

  /// Verdadeiro quando a origem publica um arquivo diferente do instalado.
  /// Não persistido: resultado da última verificação manual.
  final bool updateAvailable;

  /// Progresso (0–1) do cálculo de SHA-256, apenas em memória.
  final double? verifyProgress;

  bool get isInstalled => status == InstallStatus.installed;

  double? get downloadFraction =>
      totalBytes > 0 ? (downloadedBytes / totalBytes).clamp(0.0, 1.0) : null;

  ModelInstallation copyWith({
    InstallStatus? status,
    int? downloadedBytes,
    int? totalBytes,
    String? Function()? filePath,
    String? Function()? verifiedSha256,
    String? Function()? revision,
    String? Function()? errorMessage,
    DateTime? Function()? installedAt,
    DateTime? updatedAt,
    bool? updateAvailable,
    double? Function()? verifyProgress,
  }) {
    return ModelInstallation(
      modelId: modelId,
      status: status ?? this.status,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      filePath: filePath != null ? filePath() : this.filePath,
      verifiedSha256: verifiedSha256 != null
          ? verifiedSha256()
          : this.verifiedSha256,
      revision: revision != null ? revision() : this.revision,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      installedAt: installedAt != null ? installedAt() : this.installedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updateAvailable: updateAvailable ?? this.updateAvailable,
      verifyProgress: verifyProgress != null
          ? verifyProgress()
          : this.verifyProgress,
    );
  }
}
