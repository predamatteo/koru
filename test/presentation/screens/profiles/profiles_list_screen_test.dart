import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/profile_types.dart';
import 'package:koru/data/database/app_database.dart';
import 'package:koru/data/models/profile_model.dart';
import 'package:koru/data/repositories/profile_repository.dart';
import 'package:koru/platform/profile_channel.dart';
import 'package:koru/presentation/providers/profile_providers.dart';
import 'package:koru/presentation/providers/unlock_challenge_provider.dart';
import 'package:koru/presentation/widgets/unlock_challenge_dialog.dart';
import 'package:koru/domain/entities/unlock_challenge.dart';
import 'package:koru/presentation/screens/profiles/profiles_list_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../../_helpers/l10n_test_utils.dart';
import '../../../_helpers/widget_test_utils.dart';

class _MockRepo extends Mock implements ProfileRepository {}

class _MockChannel extends Mock implements ProfileChannel {}

class _FixedLevel extends UnlockChallengeNotifier {
  @override
  UnlockChallengeLevel build() => UnlockChallengeLevel.gentle;
}

void main() {
  late _MockRepo repo;
  setUp(() => repo = _MockRepo());

  /// Una riga vera presa dal DB, così il test non ricopia ogni colonna.
  Future<ProfileModel> profile({
    int mode = BlockingMode.blocklist,
    bool enabled = true,
    DateTime? pausedUntil,
  }) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final channel = _MockChannel();
    when(() => channel.notifyProfileChanged(any())).thenAnswer((_) async {});
    final real = ProfileRepository(db: db, channel: channel);
    final id = await real.createProfile(title: 'Sera', blockingMode: mode);
    final row = (await db.getProfileById(id))!.copyWith(
      isEnabled: enabled,
      pausedUntil: pausedUntil?.millisecondsSinceEpoch ?? 0,
    );
    await db.close();
    return ProfileModel(data: row);
  }

  Future<void> pump(WidgetTester tester, ProfileModel p) => pumpKoruWidget(
    tester,
    const ProfilesListScreen(),
    overrides: [
      profilesProvider.overrideWith((ref) => Stream.value([p])),
      profileRepositoryProvider.overrideWithValue(repo),
      unlockChallengeLevelProvider.overrideWith(_FixedLevel.new),
    ],
  );

  testWidgets('la pausa passa dalla scelta della durata e poi dalla sfida', (
    tester,
  ) async {
    final p = (await tester.runAsync(profile))!;
    await pump(tester, p);
    await tester.tap(find.text(enL10n.profilesPause));
    await tester.pumpAndSettle();
    await tester.tap(find.text(enL10n.profilesPauseMinutes(15)));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(UnlockChallengeDialog), findsOneWidget);
    verifyNever(() => repo.setPausedUntil(any(), any()));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('in pausa: si vede e si riprende senza sfida', (tester) async {
    when(() => repo.setPausedUntil(any(), any())).thenAnswer((_) async {});
    final p = (await tester.runAsync(
      () => profile(pausedUntil: DateTime.now().add(const Duration(hours: 1))),
    ))!;
    await pump(tester, p);
    expect(find.textContaining('Paused until'), findsOneWidget);
    await tester.tap(find.text(enL10n.profilesResume));
    await tester.pump();
    verify(() => repo.setPausedUntil(p.id, null)).called(1);
  });

  testWidgets('spento: niente pausa; allowlist: conteggio col suo verso', (
    tester,
  ) async {
    final p = (await tester.runAsync(
      () => profile(enabled: false, mode: BlockingMode.allowlist),
    ))!;
    await pump(tester, p);
    expect(find.text(enL10n.profilesPause), findsNothing);
    expect(
      find.text(enL10n.profilesAppsAllowed(0).toUpperCase()),
      findsOneWidget,
    );
  });
}
