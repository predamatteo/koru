/// Quando un profilo è attivo nella settimana, come insieme di minuti.
///
/// Serve a una sola domanda: una modifica di giorni / fasce orarie
/// **indebolisce** il profilo? Lo fa se esiste un minuto della settimana in cui
/// prima bloccava e dopo no. Ridurre "tutto il giorno" a 09:00–09:01 o togliere
/// tutti i giorni equivale a spegnere il profilo, e lo spegnimento passa dalla
/// sfida di sblocco: senza questo confronto bastava l'editor per aggirarla.
///
/// Semantica degli intervalli IDENTICA a `BlockPolicyEvaluator.isNowInInterval`
/// lato Kotlin: `from == to` copre l'intera giornata, `from > to` scavalca la
/// mezzanotte (la coda dopo le 00:00 vale per lo stesso giorno della
/// settimana, come lì, dove il giorno è quello corrente). Con il vincolo orario
/// acceso e nessuna fascia il profilo non è mai attivo.
class ScheduleCoverage {
  ScheduleCoverage._(this._minutes);

  /// [dayFlags]: bit Lun=1 … Dom=64 (vedi `DayFlags`).
  /// [timeEnabled]: false ⇒ il profilo vale tutto il giorno nei giorni scelti.
  factory ScheduleCoverage({
    required int dayFlags,
    required bool timeEnabled,
    required List<({int from, int to})> intervals,
  }) {
    final dayMinutes = <int>{};
    if (!timeEnabled) {
      for (var m = 0; m < _minutesPerDay; m++) {
        dayMinutes.add(m);
      }
    } else {
      for (final iv in intervals) {
        for (var m = 0; m < _minutesPerDay; m++) {
          if (_inInterval(m, iv.from, iv.to)) dayMinutes.add(m);
        }
      }
    }
    final all = <int>{};
    for (var day = 0; day < 7; day++) {
      if (dayFlags & (1 << day) == 0) continue;
      for (final m in dayMinutes) {
        all.add(day * _minutesPerDay + m);
      }
    }
    return ScheduleCoverage._(all);
  }

  static const _minutesPerDay = 1440;

  final Set<int> _minutes;

  static bool _inInterval(int now, int from, int to) {
    if (from == to) return true;
    if (from < to) return now >= from && now < to;
    return now >= from || now < to;
  }

  /// Passare da [from] a [to] lascia scoperto almeno un minuto prima coperto?
  static bool isWeakening(ScheduleCoverage from, ScheduleCoverage to) =>
      !to._minutes.containsAll(from._minutes);
}
