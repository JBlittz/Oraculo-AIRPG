enum MemoryNoteSource { ai, user }

/// Ponto importante da aventura. Notas formam a "memória fixa" que acompanha
/// toda mensagem enviada ao Mestre, mesmo depois que as mensagens antigas
/// deixam de caber na janela de contexto (elas continuam salvas no aparelho).
class MemoryNote {
  const MemoryNote({
    required this.id,
    required this.sessionId,
    required this.text,
    required this.createdAt,
    this.source = MemoryNoteSource.ai,
  });

  final String id;
  final String sessionId;
  final String text;
  final DateTime createdAt;
  final MemoryNoteSource source;

  MemoryNote copyWith({String? text}) => MemoryNote(
    id: id,
    sessionId: sessionId,
    text: text ?? this.text,
    createdAt: createdAt,
    source: source,
  );
}
