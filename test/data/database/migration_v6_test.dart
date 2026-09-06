import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/profile_types.dart';
import 'package:koru/data/database/app_database.dart';

/// Migrazione v5 → v6: `profiles.skip_allowance`, il budget di "Apri comunque"
/// che ogni profilo concede per sessione di blocco.
///
/// Merita un test suo per due ragioni, entrambe silenziose se sbagliate:
///  1. la colonna la legge anche il **nativo** (`getEnabledProfiles`): se la
///     `ALTER TABLE` non parte, quella SELECT fallisce e l'enforcement si
///     spegne senza un errore visibile all'utente;
///  2. il default deve essere `-1` (skip illimitati). Un default diverso
///     stringerebbe di colpo i blocchi di ogni profilo già esistente durante
///     un semplice aggiornamento dell'app — un cambio di comportamento che
///     nessuno ha chiesto.
void main() {
  group('migrazione v5 → v6 (skip_allowance)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    Future<List<String>> profileColumns() async {
      final rows = await db.customSelect('PRAGMA table_info(profiles)').get();
      return [for (final r in rows) r.read<String>('name')];
    }

    test('lo schema corrente è alla versione 6', () {
      expect(db.schemaVersion, 6);
    });

    test('lo schema nuovo contiene skip_allowance', () async {
      await db.getAllProfiles(); // forza onCreate
      expect(await profileColumns(), contains('skip_allowance'));
    });

    test('un profilo nuovo nasce con skip illimitati', () async {
      final id = await db.insertProfile(
        ProfilesCompanion.insert(title: const Value('Sera')),
      );
      final profile = await db.getProfileById(id);
      expect(profile!.skipAllowance, SkipAllowance.unlimited);
    });

    test('la migrazione aggiunge la colonna a un DB pre-v6', () async {
      await db.getAllProfiles();
      // Simula lo schema v5: la colonna non c'era.
      await db.customStatement('ALTER TABLE profiles DROP COLUMN skip_allowance');
      expect(await profileColumns(), isNot(contains('skip_allowance')));

      await db.migration.onUpgrade(db.createMigrator(), 5, 6);

      expect(await profileColumns(), contains('skip_allowance'));
    });

    test('i profili già esistenti restano a skip illimitati', () async {
      await db.getAllProfiles();
      await db.customStatement('ALTER TABLE profiles DROP COLUMN skip_allowance');
      await db.customStatement(
        "INSERT INTO profiles (title) VALUES ('Profilo storico')",
      );

      await db.migration.onUpgrade(db.createMigrator(), 5, 6);

      final profiles = await db.getAllProfiles();
      expect(profiles, hasLength(1));
      expect(profiles.single.skipAllowance, SkipAllowance.unlimited);
    });
  });
}
