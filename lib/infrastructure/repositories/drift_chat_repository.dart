import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/ids.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/memory_note.dart';
import '../../domain/repositories/chat_repository.dart';
import '../database/app_database.dart';

class DriftChatRepository implements ChatRepository {
  DriftChatRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<ChatSession>> watchSessions({int limit = 50}) {
    final query = _db.select(_db.chatSessions)
      ..orderBy([(s) => OrderingTerm.desc(s.updatedAt)])
      ..limit(limit);
    return query.watch().asyncMap((rows) async {
      final result = <ChatSession>[];
      for (final r in rows) {
        final last =
            await (_db.select(_db.chatMessages)
                  ..where((m) => m.sessionId.equals(r.id))
                  ..orderBy([(m) => OrderingTerm.desc(m.createdAt)])
                  ..limit(1))
                .getSingleOrNull();
        result.add(_session(r, preview: last?.content));
      }
      return result;
    });
  }

  @override
  Future<ChatSession?> getSession(String id) async {
    final row = await (_db.select(
      _db.chatSessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    return row == null ? null : _session(row);
  }

  @override
  Future<ChatSession> createSession({
    required String title,
    String? modelId,
    String? promptId,
    int? promptVersion,
  }) async {
    final now = DateTime.now();
    final row = SessionRow(
      id: newId(),
      title: title,
      createdAt: now,
      updatedAt: now,
      modelId: modelId,
      promptId: promptId,
      promptVersion: promptVersion,
    );
    await _db.into(_db.chatSessions).insert(row);
    return _session(row);
  }

  @override
  Future<void> renameSession(String id, String title) =>
      (_db.update(_db.chatSessions)..where((s) => s.id.equals(id))).write(
        ChatSessionsCompanion(title: Value(title)),
      );

  @override
  Future<void> deleteSession(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.chatMessages,
    )..where((m) => m.sessionId.equals(id))).go();
    await (_db.delete(_db.chatSessions)..where((s) => s.id.equals(id))).go();
  });

  @override
  Future<List<ChatMessage>> recentMessages(
    String sessionId, {
    int limit = 100,
  }) async {
    final rows =
        await (_db.select(_db.chatMessages)
              ..where((m) => m.sessionId.equals(sessionId))
              ..orderBy([
                (m) => OrderingTerm.desc(m.createdAt),
                (m) => OrderingTerm.desc(m.rowId),
              ])
              ..limit(limit))
            .get();
    return rows.reversed.map(_message).toList();
  }

  @override
  Future<List<ChatMessage>> messagesBefore(
    String sessionId,
    DateTime before, {
    int limit = 100,
  }) async {
    final rows =
        await (_db.select(_db.chatMessages)
              ..where(
                (m) =>
                    m.sessionId.equals(sessionId) &
                    m.createdAt.isSmallerThanValue(before),
              )
              ..orderBy([
                (m) => OrderingTerm.desc(m.createdAt),
                (m) => OrderingTerm.desc(m.rowId),
              ])
              ..limit(limit))
            .get();
    return rows.reversed.map(_message).toList();
  }

  @override
  Future<List<MemoryNote>> memoryNotes(String sessionId) async {
    final rows =
        await (_db.select(_db.memoryNotes)
              ..where((n) => n.sessionId.equals(sessionId))
              ..orderBy([
                (n) => OrderingTerm.asc(n.createdAt),
                (n) => OrderingTerm.asc(n.rowId),
              ]))
            .get();
    return [
      for (final r in rows)
        MemoryNote(
          id: r.id,
          sessionId: r.sessionId,
          text: r.body,
          createdAt: r.createdAt,
          source: r.source == 'user'
              ? MemoryNoteSource.user
              : MemoryNoteSource.ai,
        ),
    ];
  }

  @override
  Future<void> addMemoryNote(MemoryNote note) => _db
      .into(_db.memoryNotes)
      .insert(
        MemoryNotesCompanion.insert(
          id: note.id,
          sessionId: note.sessionId,
          body: note.text,
          source: Value(note.source.name),
          createdAt: note.createdAt,
        ),
      );

  @override
  Future<void> updateMemoryNote(String id, String text) =>
      (_db.update(_db.memoryNotes)..where((n) => n.id.equals(id))).write(
        MemoryNotesCompanion(body: Value(text)),
      );

  @override
  Future<void> deleteMemoryNote(String id) =>
      (_db.delete(_db.memoryNotes)..where((n) => n.id.equals(id))).go();

  @override
  Future<int> countMessages(String sessionId) async {
    final count = _db.chatMessages.id.count();
    final row =
        await (_db.selectOnly(_db.chatMessages)
              ..addColumns([count])
              ..where(_db.chatMessages.sessionId.equals(sessionId)))
            .getSingle();
    return row.read(count) ?? 0;
  }

  @override
  Future<void> addMessage(ChatMessage message) => _db.transaction(() async {
    await _db
        .into(_db.chatMessages)
        .insert(
          ChatMessagesCompanion.insert(
            id: message.id,
            sessionId: message.sessionId,
            role: message.role.storageKey,
            content: message.content,
            status: Value(message.status.name),
            createdAt: message.createdAt,
            modelId: Value(message.modelId),
            metricsJson: Value(
              message.metrics == null
                  ? null
                  : jsonEncode(message.metrics!.toJson()),
            ),
          ),
        );
    await (_db.update(
      _db.chatSessions,
    )..where((s) => s.id.equals(message.sessionId))).write(
      ChatSessionsCompanion(
        updatedAt: Value(message.createdAt),
        modelId: message.modelId == null
            ? const Value.absent()
            : Value(message.modelId),
      ),
    );
  });

  ChatSession _session(SessionRow r, {String? preview}) => ChatSession(
    id: r.id,
    title: r.title,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
    modelId: r.modelId,
    promptId: r.promptId,
    promptVersion: r.promptVersion,
    lastMessagePreview: preview,
  );

  ChatMessage _message(MessageRow r) => ChatMessage(
    id: r.id,
    sessionId: r.sessionId,
    role: MessageRole.fromStorage(r.role),
    content: r.content,
    createdAt: r.createdAt,
    status: MessageStatus.fromStorage(r.status),
    modelId: r.modelId,
    metrics: r.metricsJson == null
        ? null
        : GenerationMetrics.fromJson(
            (jsonDecode(r.metricsJson!) as Map).cast<String, Object?>(),
          ),
  );
}
