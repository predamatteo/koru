import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/data/database/app_database.dart';

/// Migrazione v6 → v7: via le tabelle morte. Distruttiva, quindi il punto da
/// proteggere è cosa NON deve cancellare: ciò che l'utente può aver scritto.
void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<bool> exists(String name) async => (await db.customSelect(
        "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
        variables: [Variable<String>(name)],
      ).get())
          .isNotEmpty;
  Future<void> upgrade() =>
      db.migration.onUpgrade(db.createMigrator(), 6, 7);

  test('lo schema corrente è alla versione 7', () {
    expect(db.schemaVersion, 7);
  });

  test('le tabelle tecniche cadono anche se piene', () async {
    await db.customStatement(
        'CREATE TABLE block_sessions (id INTEGER PRIMARY KEY, name TEXT)');
    await db.customStatement("INSERT INTO block_sessions (name) VALUES ('x')");
    await upgrade();
    expect(await exists('block_sessions'), isFalse);
  });

  test('le tabelle con dati dell\'utente cadono solo se vuote', () async {
    await db.customStatement(
        'CREATE TABLE journal_entries (id INTEGER PRIMARY KEY, body TEXT)');
    await db.customStatement(
        'CREATE TABLE mood_check_ins (id INTEGER PRIMARY KEY, mood INTEGER)');
    await db.customStatement(
        "INSERT INTO journal_entries (body) VALUES ('oggi bene')");
    await upgrade();
    expect(await exists('mood_check_ins'), isFalse);
    expect(await exists('journal_entries'), isTrue);
  });

  test('è idempotente e non tocca le tabelle vive', () async {
    await upgrade();
    await upgrade();
    expect(await db.getAllProfiles(), isEmpty);
    expect(await exists('restricted_access_events'), isTrue);
  });
}
