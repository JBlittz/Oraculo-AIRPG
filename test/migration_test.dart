import 'package:airpg/domain/entities/background_spec.dart';
import 'package:airpg/infrastructure/database/app_database.dart';
import 'package:airpg/infrastructure/repositories/drift_chat_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('banco da versão 2 sobe até a atual sem perder conversas', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
CREATE TABLE chat_sessions (
  id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL,
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
  model_id TEXT, prompt_id TEXT, prompt_version INTEGER);
CREATE TABLE chat_messages (
  id TEXT NOT NULL PRIMARY KEY,
  session_id TEXT NOT NULL REFERENCES chat_sessions (id) ON DELETE CASCADE,
  role TEXT NOT NULL, content TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'complete', created_at INTEGER NOT NULL,
  model_id TEXT, metrics_json TEXT);
CREATE INDEX idx_messages_session_time ON chat_messages (session_id, created_at);
CREATE TABLE memory_notes (
  id TEXT NOT NULL PRIMARY KEY,
  session_id TEXT NOT NULL REFERENCES chat_sessions (id) ON DELETE CASCADE,
  body TEXT NOT NULL, source TEXT NOT NULL DEFAULT 'ai',
  created_at INTEGER NOT NULL);
CREATE INDEX idx_memory_session_time ON memory_notes (session_id, created_at);
CREATE TABLE model_installations (
  model_id TEXT NOT NULL PRIMARY KEY, status TEXT NOT NULL,
  downloaded_bytes INTEGER NOT NULL DEFAULT 0,
  total_bytes INTEGER NOT NULL DEFAULT 0, file_path TEXT,
  verified_sha256 TEXT, revision TEXT, error_message TEXT,
  installed_at INTEGER, updated_at INTEGER NOT NULL);
CREATE TABLE app_settings (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
INSERT INTO chat_sessions VALUES ('s1','Antiga',1700000000,1700000100,'m','game_master_basic',2);
INSERT INTO chat_messages VALUES ('a','s1','user','oi','complete',1700000001,NULL,NULL);
INSERT INTO chat_messages VALUES ('b','s1','master','olá','complete',1700000002,'m',NULL);
PRAGMA user_version = 2;
''');
        },
      ),
    );
    final repo = DriftChatRepository(db);

    final s = await repo.getSession('s1');
    expect(s!.title, 'Antiga');
    expect(s.background, isNull);
    expect(s.backgroundLocked, isFalse);
    expect(s.character, isNull);
    // Colunas da versão 4: campanhas antigas já nascem prontas.
    expect(s.isReady, isTrue);
    expect(s.directMode, isFalse);
    expect(s.worldDoc, isNull);
    expect((await repo.recentMessages('s1')).map((m) => m.role.name), [
      'user',
      'master',
    ]);

    // As colunas e a tabela novas funcionam.
    await repo.saveBackground('s1', BackgroundSpec.parse('#101020 | #ffcc00 | lua'));
    await repo.setBackgroundLocked('s1', true);
    await repo.saveImageStyle('s1', 'ink');
    final again = await repo.getSession('s1');
    expect(again!.background!.motifs, ['lua']);
    expect(again.backgroundLocked, isTrue);
    expect(again.imageStyle, 'ink');
    expect(await repo.images('s1'), isEmpty);
    await db.close();
  });
}
