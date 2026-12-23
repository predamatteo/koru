import 'package:drift/drift.dart';

/// Profile = insieme di regole di blocco attivate su condizioni (orario, giorni, usage).
///
/// Koru aggiunge rispetto ad app_blocker originale:
/// - colorHex: colore per badge profilo in UI
/// - presetId: id del preset originale (null se custom). Usato dagli onboarding presets.
class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withDefault(const Constant(''))();
  IntColumn get typeCombinations => integer().withDefault(const Constant(0))();
  IntColumn get onConditions => integer().withDefault(const Constant(0))();
  IntColumn get operator => integer().withDefault(const Constant(0))();
  IntColumn get dayFlags => integer().withDefault(const Constant(127))();
  /// Silenzia le notifiche delle app bloccate mentre il profilo è attivo.
  /// Il default SQL resta `true` per non ricostruire la tabella: chi inserisce
  /// passa SEMPRE il valore (vedi `ProfileRepository.createProfile`).
  BoolColumn get blockNotifications => boolean().withDefault(const Constant(true))();
  BoolColumn get blockLaunch => boolean().withDefault(const Constant(true))();
  BoolColumn get addNewApplications => boolean().withDefault(const Constant(false))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  IntColumn get lastStartTime => integer().withDefault(const Constant(0))();
  IntColumn get onUntil => integer().withDefault(const Constant(0))();
  IntColumn get lockedUntil => integer().withDefault(const Constant(0))();
  IntColumn get lockAt => integer().withDefault(const Constant(0))();
  IntColumn get pausedUntil => integer().withDefault(const Constant(0))();
  IntColumn get blockingMode => integer().withDefault(const Constant(0))();
  TextColumn get emoji => text().withDefault(const Constant('NoIcon'))();
  BoolColumn get blockUnsupportedBrowsers => boolean().withDefault(const Constant(false))();
  BoolColumn get blockAdultContent => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get colorHex => text().withDefault(const Constant('#5C8262'))();
  IntColumn get presetId => integer().nullable()();

  /// Quanti "Apri comunque" il profilo concede per SESSIONE di blocco
  /// (= per finestra di attivazione; senza fasce orarie la sessione è il
  /// giorno). Semantica dei valori, letta identica da Drift e dal nativo:
  ///
  ///   -1  illimitati — comportamento storico, ed è il default: un profilo
  ///       che esisteva prima di questa colonna non cambia di una virgola.
  ///    0  NESSUNO skip: il blocco è permanente finché il profilo è attivo.
  ///       L'overlay non mostra il countdown, mostra il lucchetto — la
  ///       stessa forma del cap giornaliero strict.
  ///   >0  massimo di skip concessi nella sessione corrente. Esauriti,
  ///       l'overlay diventa quello del caso 0 fino alla sessione dopo.
  ///
  /// Il conteggio degli skip consumati NON sta qui: vive lato nativo in
  /// `SkipAllowanceStore` (file, cross-process). Questa colonna è solo la
  /// regola, che il nativo legge — vedi `DbSchema.Profiles.SKIP_ALLOWANCE`.
  IntColumn get skipAllowance => integer().withDefault(const Constant(-1))();
}
