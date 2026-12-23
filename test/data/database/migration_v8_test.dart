import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/data/database/app_database.dart';

/// v7 → v8: `block_notifications` diventa una regola vera. Prima valeva `true`
/// ovunque senza effetto: la migrazione deve spegnerla, o ogni profilo
/// esistente comincerebbe a togliere notifiche da solo.
void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('spegne la regola sui profili esistenti, e solo quella', () async {
    expect(db.schemaVersion, 8);
    final id = await db.insertProfile(
      ProfilesCompanion.insert(
        title: const Value('Sera'),
        blockNotifications: const Value(true),
        blockAdultContent: const Value(true),
      ),
    );
    await db.migration.onUpgrade(db.createMigrator(), 7, 8);
    final p = (await db.getProfileById(id))!;
    expect(p.blockNotifications, isFalse);
    expect(p.blockAdultContent, isTrue);
    expect(p.title, 'Sera');
  });
}
