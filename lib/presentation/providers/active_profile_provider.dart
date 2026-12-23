import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/profile_types.dart';
import '../../core/di/providers.dart';
import '../../core/utils/schedule_utils.dart';
import '../../data/database/app_database.dart';
import '../../data/models/profile_model.dart';
import 'profile_providers.dart';

/// Emette la lista di profili attivi nel momento corrente.
/// Re-evaluta ogni minuto + ogni volta che la lista profili cambia.
final activeProfilesProvider = StreamProvider<List<ProfileModel>>((ref) async* {
  final allProfiles = ref.watch(profilesProvider);
  final profiles = allProfiles.valueOrNull ?? const <ProfileModel>[];

  Iterable<ProfileModel> evaluate(String? ssid) sync* {
    final now = DateTime.now();
    for (final p in profiles) {
      if (!p.isEnabled) continue;
      if (p.data.pausedUntil < 0) continue;
      if (p.data.pausedUntil > 0 && p.data.pausedUntil > now.millisecondsSinceEpoch) {
        continue;
      }
      // Intervalli DISABILITATI esclusi come nella query nativa
      // (getIntervalsForProfile: `AND is_enabled = 1`).
      final slots = ProfileType.hasType(p.typeCombinations, ProfileType.time)
          ? p.intervals.where((iv) => iv.isEnabled)
          : const <Interval>[];
      final scheduled = slots.isEmpty
          ? ScheduleUtils.isTodayActive(p.dayFlags, now: now)
          : slots.any((iv) => ScheduleUtils.coversNow(
                dayFlags: p.dayFlags,
                fromMinutes: iv.fromMinutes,
                toMinutes: iv.toMinutes,
                now: now,
              ));
      if (!scheduled) continue;

      // Come il nativo: `null` = nome illeggibile ⇒ vincolo ignorato.
      if (p.wifiSsids.isNotEmpty && ssid != null && !p.wifiSsids.contains(ssid)) {
        continue;
      }

      if (p.data.onUntil > 0 && now.millisecondsSinceEpoch > p.data.onUntil) continue;
      yield p;
    }
  }

  // La rete si legge solo se serve a qualcuno: è una chiamata al nativo.
  final needsWifi = profiles.any((p) => p.isEnabled && p.wifiSsids.isNotEmpty);
  Future<List<ProfileModel>> snapshot() async {
    String? ssid;
    if (needsWifi) {
      try {
        ssid = await ref
            .read(platformChannelServiceProvider)
            .blocking
            .getCurrentWifiSsid();
      } catch (_) {
        // Canale non disponibile: come "illeggibile", vincolo ignorato.
      }
    }
    return evaluate(ssid).toList(growable: false);
  }

  yield await snapshot();
  await for (final _ in Stream.periodic(const Duration(minutes: 1))) {
    yield await snapshot();
  }
});
