import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/ids.dart';
import '../../domain/entities/background_spec.dart';
import '../../domain/entities/campaign_image.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/memory_note.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../engine/character.dart';
import '../../engine/combat.dart';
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
                  ..where(
                    (m) =>
                        m.sessionId.equals(r.id) &
                        m.role.isIn(const ['user', 'master']),
                  )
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
    String? worldId,
    Character? character,
    String? worldDoc,
    String? storyPlan,
    SetupStatus setupStatus = SetupStatus.ready,
    int setupStep = 0,
    String? setupInput,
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
      backgroundLocked: false,
      setupStatus: setupStatus.name,
      setupStep: setupStep,
      setupInput: setupInput,
      directMode: false,
      worldDoc: worldDoc,
      storyPlan: storyPlan,
      worldId: worldId,
      characterJson: character == null ? null : jsonEncode(character.toJson()),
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
    await (_db.delete(
      _db.generatedImages,
    )..where((i) => i.sessionId.equals(id))).go();
    await (_db.delete(_db.chatSessions)..where((s) => s.id.equals(id))).go();
    await (_db.delete(
      _db.appSettings,
    )..where((s) => s.key.equals(_draftKey(id)))).go();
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

  @override
  Future<void> deleteMessage(String messageId) =>
      (_db.delete(_db.chatMessages)..where((m) => m.id.equals(messageId))).go();

  @override
  Future<void> saveWorldDoc(String sessionId, String? doc) =>
      _update(sessionId, ChatSessionsCompanion(worldDoc: Value(doc)));

  @override
  Future<void> saveStoryPlan(String sessionId, String? plan) =>
      _update(sessionId, ChatSessionsCompanion(storyPlan: Value(plan)));

  @override
  Future<void> setDirectMode(String sessionId, bool value) =>
      _update(sessionId, ChatSessionsCompanion(directMode: Value(value)));

  @override
  Future<void> failStaleSetups() =>
      (_db.update(
        _db.chatSessions,
      )..where((s) => s.setupStatus.equals(SetupStatus.creating.name))).write(
        ChatSessionsCompanion(
          setupStatus: Value(SetupStatus.failed.name),
          setupError: const Value('A criação foi interrompida.'),
        ),
      );

  @override
  Future<void> saveSetup(
    String sessionId, {
    required SetupStatus status,
    required int step,
    String? error,
  }) => _update(
    sessionId,
    ChatSessionsCompanion(
      setupStatus: Value(status.name),
      setupStep: Value(step),
      setupError: Value(error),
    ),
  );

  Future<void> _update(String id, ChatSessionsCompanion values) => (_db.update(
    _db.chatSessions,
  )..where((s) => s.id.equals(id))).write(values);

  @override
  Future<void> saveBackground(String sessionId, BackgroundSpec? spec) =>
      _update(
        sessionId,
        ChatSessionsCompanion(
          backgroundJson: Value(
            spec == null ? null : jsonEncode(spec.toJson()),
          ),
        ),
      );

  @override
  Future<void> setBackgroundLocked(String sessionId, bool locked) => _update(
    sessionId,
    ChatSessionsCompanion(backgroundLocked: Value(locked)),
  );

  @override
  Future<void> saveImageStyle(String sessionId, String? style) =>
      _update(sessionId, ChatSessionsCompanion(imageStyle: Value(style)));

  @override
  Future<void> saveCharacter(String sessionId, Character character) => _update(
    sessionId,
    ChatSessionsCompanion(characterJson: Value(jsonEncode(character.toJson()))),
  );

  @override
  Future<void> saveCombat(String sessionId, Combat? combat) => _update(
    sessionId,
    ChatSessionsCompanion(
      combatJson: Value(combat == null ? null : jsonEncode(combat.toJson())),
    ),
  );

  @override
  Future<List<CampaignImage>> images(String sessionId) async {
    final rows =
        await (_db.select(_db.generatedImages)
              ..where((i) => i.sessionId.equals(sessionId))
              ..orderBy([
                (i) => OrderingTerm.desc(i.createdAt),
                (i) => OrderingTerm.desc(i.rowId),
              ]))
            .get();
    return [
      for (final r in rows)
        CampaignImage(
          id: r.id,
          sessionId: r.sessionId,
          fileName: r.fileName,
          kind: ImageKind.values.firstWhere(
            (k) => k.name == r.kind,
            orElse: () => ImageKind.place,
          ),
          prompt: r.prompt,
          createdAt: r.createdAt,
        ),
    ];
  }

  @override
  Future<void> addImage(CampaignImage image) => _db
      .into(_db.generatedImages)
      .insert(
        GeneratedImagesCompanion.insert(
          id: image.id,
          sessionId: image.sessionId,
          fileName: image.fileName,
          kind: image.kind.name,
          prompt: image.prompt,
          createdAt: image.createdAt,
        ),
      );

  @override
  Future<void> deleteImage(String imageId) => _db.transaction(() async {
    await (_db.delete(
      _db.generatedImages,
    )..where((i) => i.id.equals(imageId))).go();
    await (_db.delete(_db.chatMessages)..where(
          (m) =>
              m.role.equals(MessageRole.image.name) & m.content.equals(imageId),
        ))
        .go();
  });

  static String _draftKey(String? sessionId) => 'draft:${sessionId ?? 'new'}';

  @override
  Future<String> loadDraft(String? sessionId) async =>
      (await (_db.select(_db.appSettings)
                ..where((s) => s.key.equals(_draftKey(sessionId))))
              .getSingleOrNull())
          ?.value ??
      '';

  @override
  Future<void> saveDraft(String? sessionId, String text) async {
    final key = _draftKey(sessionId);
    if (text.isEmpty) {
      await (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
    } else {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(SettingRow(key: key, value: text));
    }
  }

  ChatSession _session(SessionRow r, {String? preview}) {
    Map<String, Object?>? json(String? raw) {
      if (raw == null) return null;
      try {
        return (jsonDecode(raw) as Map).cast<String, Object?>();
      } catch (_) {
        return null;
      }
    }

    Character? character;
    Combat? combat;
    try {
      final c = json(r.characterJson);
      character = c == null ? null : Character.fromJson(c);
      final b = json(r.combatJson);
      combat = b == null ? null : Combat.fromJson(b);
    } catch (_) {
      // Dados ilegíveis: a campanha abre sem ficha em vez de travar o app.
    }
    return ChatSession(
      id: r.id,
      title: r.title,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      modelId: r.modelId,
      promptId: r.promptId,
      promptVersion: r.promptVersion,
      lastMessagePreview: preview,
      background: BackgroundSpec.fromJson(json(r.backgroundJson)),
      backgroundLocked: r.backgroundLocked,
      imageStyle: r.imageStyle,
      worldId: r.worldId,
      character: character,
      combat: combat,
      worldDoc: r.worldDoc,
      storyPlan: r.storyPlan,
      setupStatus: SetupStatus.fromStorage(r.setupStatus),
      setupStep: r.setupStep,
      setupError: r.setupError,
      setupInput: r.setupInput,
      directMode: r.directMode,
    );
  }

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
