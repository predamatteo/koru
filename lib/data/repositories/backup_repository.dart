import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/constants/hive_keys.dart';
import '../../platform/blocking_channel.dart';
import '../../platform/profile_channel.dart';
import '../database/app_database.dart';
import '../local/hive_settings_service.dart';

/// Cosa è cambiato con un ripristino.
typedef RestoreSummary = ({int profiles, int skippedProfiles, int limits});

/// Backup in un file JSON di ciò che l'utente ha configurato: profili, limiti,
/// notifiche silenziate, preferiti e aspetto. Restano fuori lo storico (non è
/// configurazione) e lo strict mode, che si riattiva a mano sul telefono nuovo.
///
/// ## Il ripristino aggiunge e basta
/// Non spegne, non sostituisce e non accorcia nessuna protezione esistente.
/// Altrimenti basterebbe un file preparato a dovere per saltare la sfida di
/// sblocco. Su un telefono nuovo "aggiungere" e "ripristinare" coincidono.
class BackupRepository {
  BackupRepository({
    required AppDatabase db,
    required HiveSettingsService hive,
    required BlockingChannel blocking,
    required ProfileChannel profileChannel,
  }) : _db = db,
       _hive = hive,
       _blocking = blocking,
       _profileChannel = profileChannel;

  final AppDatabase _db;
  final HiveSettingsService _hive;
  final BlockingChannel _blocking;
  final ProfileChannel _profileChannel;

  static const _format = 'koru-backup';
  static const _version = 1;

  /// Le preferenze salvate, col controllo di tipo da rifare in lettura: un
  /// valore del tipo sbagliato in Hive farebbe fallire l'app a ogni avvio.
  static final Map<(String, String), bool Function(Object?)> _prefs = {
    (HiveKeys.settingsBox, HiveKeys.monochromeEnabled): (v) => v is bool,
    (HiveKeys.settingsBox, HiveKeys.localeCode): (v) => v is String,
    (HiveKeys.uiStateBox, HiveKeys.activeFontId): (v) => v is int,
    (HiveKeys.uiStateBox, HiveKeys.launcherLeftShortcut): (v) => v is String,
    (HiveKeys.uiStateBox, HiveKeys.launcherRightShortcut): (v) => v is String,
    (HiveKeys.uiStateBox, HiveKeys.launcherSwipeLeft): (v) => v is String,
    (HiveKeys.uiStateBox, HiveKeys.launcherSwipeRight): (v) => v is String,
    (HiveKeys.hiddenAppsBox, HiveKeys.hiddenApps): (v) =>
        v is List && v.every((e) => e is String),
    (HiveKeys.hiddenAppsBox, HiveKeys.renamedApps): (v) =>
        v is Map && v.values.every((e) => e is String),
  };

  Future<String> export() async {
    final profiles = <Map<String, dynamic>>[];
    for (final p in await _db.getAllProfiles()) {
      profiles.add({
        'profile': p.toJson(),
        'apps': [for (final r in await _db.getAppsForProfile(p.id)) r.toJson()],
        'websites': [
          for (final r in await _db.getWebsiteRulesForProfile(p.id)) r.toJson(),
        ],
        'intervals': [
          for (final r in await _db.getIntervalsForProfile(p.id)) r.toJson(),
        ],
        'wifi': [for (final w in await _db.getWifisForProfile(p.id)) w.ssid],
      });
    }
    final labels = {
      for (final a in await _db.getAllApplications()) a.packageName: a.label,
    };
    final limits = await _blocking.getAppDailyLimits();
    return const JsonEncoder.withIndent('  ').convert({
      'format': _format,
      'version': _version,
      'profiles': profiles,
      'limits': limits.map((k, v) => MapEntry(k, v.toMap())),
      'dailyReelLimit': await _blocking.getDailyReelLimit(),
      'silenced': await _blocking.getSilencedPackages(),
      'overlayCountdownSeconds': _hive.get<Object>(
        HiveKeys.settingsBox,
        HiveKeys.overlayCountdownSeconds,
      ),
      'folders': [
        for (final f in await _db.getFolders()) {'id': f.id, 'name': f.name},
      ],
      'favorites': [
        for (final f in await _db.getFavorites())
          {
            'package': f.packageName,
            'label': labels[f.packageName],
            'folder': f.folderId,
          },
      ],
      'preferences': {
        for (final (box, key) in _prefs.keys)
          if (_hive.get<Object>(box, key) case final value?) key: value,
      },
    });
  }

  /// Lancia [FormatException] se [raw] non è un backup leggibile da questa
  /// versione; in quel caso non è stato toccato nulla.
  Future<RestoreSummary> restore(String raw) async {
    final Map<String, dynamic> data;
    try {
      data = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      throw const FormatException('not a Koru backup');
    }
    if (data['format'] != _format ||
        data['version'] is! int ||
        (data['version'] as int) > _version) {
      throw const FormatException('unsupported backup');
    }

    final int added;
    final int skipped;
    try {
      (added, skipped) = await _db.transaction(() async {
        final counts = await _restoreProfiles(_list(data['profiles']));
        await _restoreFavorites(data);
        return counts;
      });
    } on TypeError {
      // Un campo mancante o del tipo sbagliato: la transazione è già annullata.
      throw const FormatException('malformed backup');
    }

    final limits = await _restoreNative(data);
    await _restorePreferences(data);
    if (added > 0) await _profileChannel.notifyProfileChanged(0);
    return (profiles: added, skippedProfiles: skipped, limits: limits);
  }

  Future<(int, int)> _restoreProfiles(List<dynamic> entries) async {
    final titles = {for (final p in await _db.getAllProfiles()) p.title};
    var added = 0;
    var skipped = 0;
    for (final entry in entries.cast<Map<String, dynamic>>()) {
      final json = entry['profile'] as Map<String, dynamic>;
      if (!titles.add(json['title'] as String)) {
        skipped++;
        continue;
      }
      final id = await _db.insertProfile(const ProfilesCompanion());
      // Sopra i valori di default, così un backup più vecchio dello schema
      // (senza le ultime colonne) resta leggibile.
      final base = (await _db.getProfileById(id))!.toJson();
      await _db
          .update(_db.profiles)
          .replace(
            Profile.fromJson({
              ...base,
              'blockNotifications': false,
              ...json,
              'id': id,
              'pausedUntil': 0,
            }),
          );
      for (final r in _list(entry['apps']).cast<Map<String, dynamic>>()) {
        final row = AppProfileRelation.fromJson({...r, 'profileId': id});
        await _db
            .into(_db.appProfileRelations)
            .insert(row.toCompanion(true).copyWith(id: const Value.absent()));
      }
      for (final r in _list(entry['websites']).cast<Map<String, dynamic>>()) {
        final row = WebsiteRule.fromJson({...r, 'profileId': id});
        await _db
            .into(_db.websiteRules)
            .insert(row.toCompanion(true).copyWith(id: const Value.absent()));
      }
      for (final r in _list(entry['intervals']).cast<Map<String, dynamic>>()) {
        final row = Interval.fromJson({...r, 'profileId': id});
        await _db
            .into(_db.intervals)
            .insert(row.toCompanion(true).copyWith(id: const Value.absent()));
      }
      await _db.setWifisForProfile(id, _list(entry['wifi']).cast<String>());
      added++;
    }
    return (added, skipped);
  }

  Future<void> _restoreFavorites(Map<String, dynamic> data) async {
    final present = {for (final f in await _db.getFavorites()) f.packageName};
    final favorites = _list(data['favorites'])
        .cast<Map<String, dynamic>>()
        .where((f) => !present.contains(f['package'] as String))
        .toList();
    // Solo le cartelle che servono: altrimenti ripristinare due volte ne
    // lascerebbe di vuote.
    final folders = {for (final f in await _db.getFolders()) f.name: f.id};
    final folderIds = <int, int>{};
    for (final f in _list(data['folders']).cast<Map<String, dynamic>>()) {
      final oldId = f['id'] as int;
      final name = f['name'] as String;
      if (!favorites.any((fav) => fav['folder'] == oldId)) continue;
      folderIds[oldId] = folders[name] ??= await _db.createFolder(name);
    }
    for (final f in favorites) {
      await _db.addFavorite(
        f['package'] as String,
        label: f['label'] as String?,
        folderId: folderIds[f['folder']],
      );
    }
  }

  /// Limiti, reel e notifiche stanno in file nativi, fuori dalla transazione.
  Future<int> _restoreNative(Map<String, dynamic> data) async {
    final current = await _blocking.getAppDailyLimits();
    final raw = data['limits'];
    final incoming = <String, AppLimitConfig>{};
    if (raw is Map<String, dynamic>) {
      for (final MapEntry(:key, :value) in raw.entries) {
        if (current.containsKey(key)) continue;
        final config = AppLimitConfig.fromAny(value);
        if (config != null) incoming[key] = config;
      }
    }
    if (incoming.isNotEmpty) {
      await _orThrow(_blocking.setAppDailyLimits({...current, ...incoming}));
    }

    final reels = data['dailyReelLimit'];
    if (reels is int &&
        reels > 0 &&
        await _blocking.getDailyReelLimit() == 0) {
      await _orThrow(_blocking.setDailyReelLimit(reels));
    }

    final silenced = _list(data['silenced']).whereType<String>().toSet();
    final already = (await _blocking.getSilencedPackages()).toSet();
    if (!already.containsAll(silenced)) {
      await _orThrow(
        _blocking.setSilencedPackages({...already, ...silenced}.toList()),
      );
    }
    return incoming.length;
  }

  Future<void> _restorePreferences(Map<String, dynamic> data) async {
    final prefs = data['preferences'];
    if (prefs is Map<String, dynamic>) {
      for (final MapEntry(key: (box, key), value: isValid) in _prefs.entries) {
        final value = prefs[key];
        if (value == null || !isValid(value)) continue;
        await _hive.put(box, key, value);
      }
    }
    // Il countdown è un attrito: si può solo allungare.
    final seconds = data['overlayCountdownSeconds'];
    final current =
        _hive.get<int>(HiveKeys.settingsBox, HiveKeys.overlayCountdownSeconds) ??
        0;
    if (seconds is int && seconds > current) {
      await _hive.put(
        HiveKeys.settingsBox,
        HiveKeys.overlayCountdownSeconds,
        seconds,
      );
    }
  }

  static List<dynamic> _list(Object? value) => value is List ? value : const [];

  static Future<void> _orThrow(Future<bool> write) async {
    if (!await write) throw StateError('native store write failed');
  }
}
