/// Uma conversa com o Mestre. Na Etapa 2 poderá ser promovida a campanha.
class ChatSession {
  const ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.modelId,
    this.promptId,
    this.promptVersion,
    this.lastMessagePreview,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Modelo usado na conversa (o último que respondeu).
  final String? modelId;

  /// Prompt de sistema usado na criação (id + versão), para rastreabilidade.
  final String? promptId;
  final int? promptVersion;

  /// Trecho da última mensagem, preenchido em listagens.
  final String? lastMessagePreview;
}
