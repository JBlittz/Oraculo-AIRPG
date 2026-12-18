import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('SessionRow')
class ChatSessions extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get modelId => text().nullable()();
  TextColumn get promptId => text().nullable()();
  IntColumn get promptVersion => integer().nullable()();
  TextColumn get backgroundJson => text().nullable()();
  BoolColumn get backgroundLocked =>
      boolean().withDefault(const Constant(false))();
  TextColumn get imageStyle => text().nullable()();
  TextColumn get worldId => text().nullable()();
  TextColumn get characterJson => text().nullable()();
  TextColumn get combatJson => text().nullable()();
  TextColumn get worldDoc => text().nullable()();
  TextColumn get storyPlan => text().nullable()();
  TextColumn get setupStatus => text().withDefault(const Constant('ready'))();
  IntColumn get setupStep => integer().withDefault(const Constant(0))();
  TextColumn get setupError => text().nullable()();
  TextColumn get setupInput => text().nullable()();
  BoolColumn get directMode => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('MessageRow')
@TableIndex(
  name: 'idx_messages_session_time',
  columns: {#sessionId, #createdAt},
)
class ChatMessages extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(ChatSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => text()();
  TextColumn get content => text()();
  TextColumn get status => text().withDefault(const Constant('complete'))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get modelId => text().nullable()();
  TextColumn get metricsJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('MemoryNoteRow')
@TableIndex(name: 'idx_memory_session_time', columns: {#sessionId, #createdAt})
class MemoryNotes extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(ChatSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get body => text()();
  TextColumn get source => text().withDefault(const Constant('ai'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ImageRow')
@TableIndex(name: 'idx_images_session_time', columns: {#sessionId, #createdAt})
class GeneratedImages extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(ChatSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get fileName => text()();
  TextColumn get kind => text()();
  TextColumn get prompt => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('InstallationRow')
class ModelInstallations extends Table {
  TextColumn get modelId => text()();
  TextColumn get status => text()();
  IntColumn get downloadedBytes => integer().withDefault(const Constant(0))();
  IntColumn get totalBytes => integer().withDefault(const Constant(0))();
  TextColumn get filePath => text().nullable()();
  TextColumn get verifiedSha256 => text().nullable()();
  TextColumn get revision => text().nullable()();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get installedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {modelId};
}

@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    ChatSessions,
    ChatMessages,
    MemoryNotes,
    GeneratedImages,
    ModelInstallations,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'airpg'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(memoryNotes);
        await m.createIndex(idxMemorySessionTime);
      }
      if (from < 3) {
        await m.addColumn(chatSessions, chatSessions.backgroundJson);
        await m.addColumn(chatSessions, chatSessions.backgroundLocked);
        await m.addColumn(chatSessions, chatSessions.imageStyle);
        await m.addColumn(chatSessions, chatSessions.worldId);
        await m.addColumn(chatSessions, chatSessions.characterJson);
        await m.addColumn(chatSessions, chatSessions.combatJson);
        await m.createTable(generatedImages);
        await m.createIndex(idxImagesSessionTime);
      }
      if (from < 4) {
        await m.addColumn(chatSessions, chatSessions.worldDoc);
        await m.addColumn(chatSessions, chatSessions.storyPlan);
        await m.addColumn(chatSessions, chatSessions.setupStatus);
        await m.addColumn(chatSessions, chatSessions.setupStep);
        await m.addColumn(chatSessions, chatSessions.setupError);
        await m.addColumn(chatSessions, chatSessions.setupInput);
        await m.addColumn(chatSessions, chatSessions.directMode);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
