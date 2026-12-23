import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/hive_keys.dart';
import 'package:koru/core/constants/profile_types.dart';
import 'package:koru/data/repositories/backup_repository.dart';
import 'package:koru/data/repositories/profile_repository.dart';
import 'package:koru/platform/blocking_channel.dart';
import 'package:mocktail/mocktail.dart';

import '../../_helpers/provider_test_utils.dart';

/// Un telefono finto: DB vero in memoria, Hive e store nativi su mappe.
class _Phone {
  _Phone() {
    addTearDown(h.dispose);
    when(() => h.hive.get<Object>(any(), any())).thenAnswer(_read);
    when(() => h.hive.get<int>(any(), any())).thenAnswer((i) => _read(i) as int?);
    when(() => h.hive.put(any(), any(), any())).thenAnswer((i) async {
      prefs[i.positionalArguments[1] as String] = i.positionalArguments[2];
    });
    when(h.blocking.getAppDailyLimits).thenAnswer((_) async => limits);
    when(() => h.blocking.setAppDailyLimits(any())).thenAnswer((i) async {
      limits = i.positionalArguments.first as Map<String, AppLimitConfig>;
      return true;
    });
    when(h.blocking.getDailyReelLimit).thenAnswer((_) async => reels);
    when(() => h.blocking.setDailyReelLimit(any())).thenAnswer((i) async {
      reels = i.positionalArguments.first as int;
      return true;
    });
    when(h.blocking.getSilencedPackages).thenAnswer((_) async => silenced);
    when(() => h.blocking.setSilencedPackages(any())).thenAnswer((i) async {
      silenced = i.positionalArguments.first as List<String>;
      return true;
    });
    when(
      () => h.profileCh.notifyProfileChanged(any()),
    ).thenAnswer((_) async {});
    when(
      () => h.profileCh.notifyProfileToggled(
        profileId: any(named: 'profileId'),
        enabled: any(named: 'enabled'),
      ),
    ).thenAnswer((_) async {});
  }

  final h = buildTestContainer();
  final prefs = <String, Object?>{};
  var limits = <String, AppLimitConfig>{};
  var reels = 0;
  var silenced = <String>[];

  Object? _read(Invocation i) => prefs[i.positionalArguments[1] as String];

  late final profiles = ProfileRepository(db: h.db, channel: h.profileCh);
  late final backup = BackupRepository(
    db: h.db,
    hive: h.hive,
    blocking: h.blocking,
    profileChannel: h.profileCh,
  );
}

void main() {
  setUpAll(() => registerFallbackValue(<String, AppLimitConfig>{}));

  Future<_Phone> configured() async {
    final phone = _Phone();
    final id = await phone.profiles.createProfile(
      title: 'Sera',
      skipAllowance: 2,
      extras: const ProfileExtras(blockAdultSites: true),
    );
    await phone.profiles.toggleProfile(id, true);
    await phone.profiles.setPausedUntil(id, DateTime(2030));
    await phone.h.db.setAppsForProfile(id, ['com.ig']);
    await phone.profiles.setIntervalsForProfile(id, [(from: 1320, to: 420)]);
    await phone.profiles.setWifisForProfile(id, ['Casa']);
    await phone.profiles.addWebsiteRule(profileId: id, name: 'reddit.com');
    final folder = await phone.h.db.createFolder('Lavoro');
    await phone.h.db.addFavorite('com.mail', label: 'Mail', folderId: folder);
    phone
      ..limits = {'com.yt': const AppLimitConfig(minutes: 30, strict: true)}
      ..reels = 50
      ..silenced = ['com.news'];
    phone.prefs[HiveKeys.monochromeEnabled] = true;
    phone.prefs[HiveKeys.overlayCountdownSeconds] = 20;
    return phone;
  }

  test('su un telefono nuovo riporta tutto', () async {
    final file = await (await configured()).backup.export();
    final phone = _Phone();
    // Un profilo in mezzo, perché gli id non coincidano per caso.
    await phone.profiles.createProfile(title: 'Altro');

    final summary = await phone.backup.restore(file);

    expect(summary, (profiles: 1, skippedProfiles: 0, limits: 1));
    final p = (await phone.h.db.getAllProfiles()).last;
    expect(p.title, 'Sera');
    expect(p.isEnabled, isTrue);
    expect(p.skipAllowance, 2);
    expect(p.blockAdultContent, isTrue);
    expect(p.pausedUntil, 0, reason: 'una pausa non si porta su un telefono');
    final db = phone.h.db;
    expect((await db.getAppsForProfile(p.id)).single.packageName, 'com.ig');
    expect((await db.getIntervalsForProfile(p.id)).single.fromMinutes, 1320);
    expect((await db.getWifisForProfile(p.id)).single.ssid, 'Casa');
    expect((await db.getWebsiteRulesForProfile(p.id)).single.name, 'reddit.com');
    final fav = (await db.getFavorites()).single;
    expect(fav.folderId, (await db.getFolders()).single.id);
    expect(phone.limits['com.yt']!.minutes, 30);
    expect(phone.reels, 50);
    expect(phone.silenced, ['com.news']);
    expect(phone.prefs[HiveKeys.monochromeEnabled], isTrue);
    expect(phone.prefs[HiveKeys.overlayCountdownSeconds], 20);
    verify(() => phone.h.profileCh.notifyProfileChanged(0)).called(1);
  });

  test('non indebolisce mai ciò che c\'è già', () async {
    final file = await (await configured()).backup.export();
    final phone = _Phone();
    final id = await phone.profiles.createProfile(title: 'Sera');
    await phone.h.db.setAppsForProfile(id, ['com.tiktok']);
    phone
      ..limits = {'com.yt': const AppLimitConfig(minutes: 5, strict: true)}
      ..reels = 10
      ..silenced = ['com.chat'];
    phone.prefs[HiveKeys.overlayCountdownSeconds] = 45;

    final summary = await phone.backup.restore(file);

    expect(summary, (profiles: 0, skippedProfiles: 1, limits: 0));
    expect(
      (await phone.h.db.getAppsForProfile(id)).single.packageName,
      'com.tiktok',
    );
    expect(phone.limits['com.yt']!.minutes, 5);
    expect(phone.reels, 10);
    expect(phone.silenced, containsAll(['com.chat', 'com.news']));
    expect(phone.prefs[HiveKeys.overlayCountdownSeconds], 45);
  });

  test('ripristinare due volte non duplica niente', () async {
    final phone = await configured();
    final file = await phone.backup.export();
    await phone.backup.restore(file);
    expect(await phone.h.db.getAllProfiles(), hasLength(1));
    expect(await phone.h.db.getFavorites(), hasLength(1));
    expect(await phone.h.db.getFolders(), hasLength(1));
  });

  test('un backup più vecchio dello schema prende i default', () async {
    final phone = _Phone();
    await phone.backup.restore(
      '{"format":"koru-backup","version":1,'
      '"profiles":[{"profile":{"title":"Vecchio"}}]}',
    );
    final p = (await phone.h.db.getAllProfiles()).single;
    expect(p.title, 'Vecchio');
    expect(p.skipAllowance, -1);
    expect(p.blockNotifications, isFalse);
  });

  test('un file sbagliato è rifiutato senza toccare nulla', () async {
    final phone = _Phone();
    for (final raw in [
      'ciao',
      '[]',
      '{}',
      '{"format":"koru-backup","version":99}',
      '{"format":"koru-backup","version":1,'
          '"profiles":[{"profile":{"title":"Ok"}},{"profile":{"title":3}}]}',
    ]) {
      await expectLater(
        phone.backup.restore(raw),
        throwsFormatException,
        reason: raw,
      );
    }
    expect(await phone.h.db.getAllProfiles(), isEmpty);
    verifyNever(() => phone.h.hive.put(any(), any(), any()));
  });

  test('una preferenza del tipo sbagliato non finisce in Hive', () async {
    final phone = _Phone();
    await phone.backup.restore(
      '{"format":"koru-backup","version":1,'
      '"preferences":{"${HiveKeys.monochromeEnabled}":"si"}}',
    );
    expect(phone.prefs, isEmpty);
  });
}
