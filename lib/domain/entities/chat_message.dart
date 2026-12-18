enum MessageRole {
  /// Fala do jogador.
  user,

  /// Narração do Mestre.
  master,

  /// Imagem gerada (o conteúdo é o id da imagem). Nunca vai ao contexto.
  image,

  /// Resultado do motor de regras (cartão de rolagem). Vai ao contexto como
  /// fala do sistema.
  event,

  /// Rolagem pedida pelo Mestre, esperando o jogador tocar em "Rolar". O
  /// conteúdo é a operação (`TESTE|Percepção|15`). Não vai ao contexto.
  roll,

  /// Instrução interna do app ao Mestre (por exemplo, abrir a campanha).
  /// Não aparece na tela; vai ao contexto.
  system;

  /// Entra no histórico enviado ao modelo.
  bool get inContext => this != image && this != roll;

  /// Aparece na conversa.
  bool get visible => this != system;

  /// Conta como fala do Mestre no histórico (o resto é "do jogador").
  bool get isAssistant => this == master;

  String get storageKey => name;

  static MessageRole fromStorage(String value) => MessageRole.values.firstWhere(
    (r) => r.name == value,
    orElse: () => MessageRole.master,
  );
}

enum MessageStatus {
  /// Mensagem completa.
  complete,

  /// Geração interrompida pelo usuário; o texto é parcial.
  interrupted;

  static MessageStatus fromStorage(String value) => MessageStatus.values
      .firstWhere((s) => s.name == value, orElse: () => MessageStatus.complete);
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    required this.createdAt,
    this.status = MessageStatus.complete,
    this.modelId,
    this.metrics,
  });

  final String id;
  final String sessionId;
  final MessageRole role;
  final String content;
  final DateTime createdAt;
  final MessageStatus status;
  final String? modelId;

  /// Métricas da geração (apenas mensagens do Mestre).
  final GenerationMetrics? metrics;
}

/// Medições de uma geração, registradas para os testes de desempenho.
class GenerationMetrics {
  const GenerationMetrics({
    required this.timeToFirstChunk,
    required this.totalDuration,
    required this.chunkCount,
    required this.characterCount,
    this.backend,
  });

  final Duration? timeToFirstChunk;
  final Duration totalDuration;

  /// Quantidade de fragmentos recebidos no streaming. O runtime não garante
  /// que cada fragmento seja exatamente um token.
  final int chunkCount;
  final int characterCount;
  final String? backend;

  /// Fragmentos por segundo durante a decodificação (após o primeiro).
  double? get chunksPerSecond {
    final first = timeToFirstChunk;
    if (first == null || chunkCount < 2) return null;
    final decode = totalDuration - first;
    if (decode.inMilliseconds <= 0) return null;
    return (chunkCount - 1) / (decode.inMilliseconds / 1000);
  }

  Map<String, Object?> toJson() => {
    'ttfcMs': timeToFirstChunk?.inMilliseconds,
    'totalMs': totalDuration.inMilliseconds,
    'chunks': chunkCount,
    'chars': characterCount,
    'backend': backend,
  };

  static GenerationMetrics? fromJson(Map<String, Object?>? json) {
    if (json == null) return null;
    final ttfc = json['ttfcMs'] as int?;
    return GenerationMetrics(
      timeToFirstChunk: ttfc == null ? null : Duration(milliseconds: ttfc),
      totalDuration: Duration(milliseconds: (json['totalMs'] as int?) ?? 0),
      chunkCount: (json['chunks'] as int?) ?? 0,
      characterCount: (json['chars'] as int?) ?? 0,
      backend: json['backend'] as String?,
    );
  }
}
