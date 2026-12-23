import '../../core/constants/profile_types.dart';
import '../database/app_database.dart';

/// Aggregato Profile + relazioni (app, websites, intervals, usage limits).
class ProfileModel {
  const ProfileModel({
    required this.data,
    this.apps = const [],
    this.websites = const [],
    this.intervals = const [],
    this.wifiSsids = const [],
  });

  final Profile data;
  final List<AppProfileRelation> apps;
  final List<WebsiteRule> websites;
  final List<Interval> intervals;

  /// Reti a cui il profilo è vincolato; vuota ⇒ nessun vincolo.
  final List<String> wifiSsids;

  // ─── Convenience getters ───────────────────────────────────────────────────
  int get id => data.id;
  String get title => data.title;

  String get emoji => data.emoji;
  String get colorHex => data.colorHex;
  bool get isEnabled => data.isEnabled;
  int get blockingMode => data.blockingMode;
  int get dayFlags => data.dayFlags;
  int get typeCombinations => data.typeCombinations;

  /// In pausa in questo istante? Una pausa scaduta non è più una pausa: nessuno
  /// azzera la colonna allo scadere.
  bool isPausedAt(DateTime now) =>
      data.pausedUntil < 0 || data.pausedUntil > now.millisecondsSinceEpoch;

  /// Skip ("Apri comunque") concessi per sessione di blocco: -1 illimitati,
  /// 0 nessuno (blocco permanente), >0 il massimo.
  int get skipAllowance => data.skipAllowance;

  ProfileExtras get extras => ProfileExtras(
    muteNotifications: data.blockNotifications,
    blockAdultSites: data.blockAdultContent,
    blockUnsupportedBrowsers: data.blockUnsupportedBrowsers,
  );

  bool get hasTimeCondition =>
      ProfileType.hasType(typeCombinations, ProfileType.time);

  // `displayTitle`, `modeLabel`, `dayFlagsLabel` e `subtitle` NON stanno qui:
  // sono testo tradotto e questo file non importa Flutter, quindi non pu\u00f2
  // leggere `AppLocalizations`. Vivono come estensione in
  // `presentation/l10n/model_labels.dart`.
}
