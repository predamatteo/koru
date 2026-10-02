import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../platform/blocking_channel.dart';
import 'achievements_provider.dart';

/// Mappa `packageName → AppLimitConfig`. Stato canonico persistito nel file
/// JSON nativo `koru_app_limits.json` (letto dal processo `:accessibility`
/// a ogni apertura app). Il Dart chiama `setAppDailyLimits` per riallineare.
class AppLimitsNotifier extends AsyncNotifier<Map<String, AppLimitConfig>> {
  @override
  Future<Map<String, AppLimitConfig>> build() async {
    final blocking = ref.watch(platformChannelServiceProvider).blocking;
    return blocking.getAppDailyLimits();
  }

  /// Imposta minuti + strict + challengeLock per [packageName]. Se
  /// `minutes <= 0` rimuove il limite. I flag omessi conservano il valore
  /// corrente (o `true` per nuovi limiti).
  Future<void> setLimit(
    String packageName,
    int minutes, {
    bool? strict,
    bool? challengeLock,
  }) async {
    // `await future`, non `state.valueOrNull ?? {}`: `setAppDailyLimits`
    // RIMPIAZZA l'intera mappa nativa, quindi partire da `{}` perché la prima
    // lettura non è ancora arrivata (o è fallita) cancellava tutti gli altri
    // limiti. Succedeva davvero: PACKAGE_REMOVED chiama `clear` subito dopo un
    // cold start. Se la lettura è fallita `future` lancia e non si scrive nulla.
    final current = await future;
    final next = {...current};
    if (minutes <= 0) {
      if (!current.containsKey(packageName)) return;
      next.remove(packageName);
    } else {
      final existing = current[packageName];
      next[packageName] = AppLimitConfig(
        minutes: minutes,
        strict: strict ?? existing?.strict ?? true,
        challengeLock: challengeLock ?? existing?.challengeLock ?? true,
      );
    }
    state = AsyncData(next);
    final saved = await ref
        .read(platformChannelServiceProvider)
        .blocking
        .setAppDailyLimits(next);
    // CR-09: il nativo ora ritorna il vero esito della scrittura atomica dello
    // store. Se `false`, il cap (stato di enforcement) NON e' stato persistito:
    // lo stato Riverpod ottimistico diverge dal disco. Lo segnaliamo invece di
    // assumere il successo silenziosamente come prima.
    if (!saved) {
      developer.log(
        'setAppDailyLimits FAILED to persist (pkg=$packageName minutes=$minutes)',
        name: 'AppLimits',
        level: 1000,
      );
    }
    await ref.read(achievementEvaluationProvider.notifier).trigger();
  }

  /// Aggiorna solo lo strict flag senza toccare i minuti. No-op se il pkg
  /// non ha già un limite.
  Future<void> setStrict(String packageName, bool strict) async {
    // Vedi `setLimit`: la mappa va letta per intero prima di riscriverla.
    final current = await future;
    final existing = current[packageName];
    if (existing == null) return;
    if (existing.strict == strict) return;
    final next = {...current};
    next[packageName] = existing.copyWith(strict: strict);
    state = AsyncData(next);
    final saved = await ref
        .read(platformChannelServiceProvider)
        .blocking
        .setAppDailyLimits(next);
    // CR-09: propaga l'esito reale del salvataggio (vedi setLimit).
    if (!saved) {
      developer.log(
        'setAppDailyLimits FAILED to persist strict flag '
        '(pkg=$packageName strict=$strict)',
        name: 'AppLimits',
        level: 1000,
      );
    }
    // Quando si abilita lo strict mode, i contatori storici non sono più
    // rilevanti (la frizione progressiva non si applica); reset esplicito.
    if (strict) {
      await ref
          .read(platformChannelServiceProvider)
          .blocking
          .resetBypassCount(packageName);
    }
  }

  Future<void> clear(String packageName) => setLimit(packageName, 0);

  /// Rimuove entry per package che non sono piu' installate sul device.
  /// No-op se non ci sono entries stale. La pulizia e' idempotente: se
  /// piu' callsite la invocano in rapida successione (es. resume +
  /// PACKAGE_REMOVED arrivati ravvicinati), il secondo trova nulla da
  /// fare e ritorna subito.
  ///
  /// Senza questa pulizia il JSON `koru_app_limits.json` cresce
  /// indefinitamente con app disinstallate, che riappaiono nella card
  /// "Today's limits" come voci fantasma.
  Future<void> cleanupUninstalled(Set<String> installedPackages) async {
    final current = state.valueOrNull;
    if (current == null || current.isEmpty) return;
    final cleaned = <String, AppLimitConfig>{
      for (final e in current.entries)
        if (installedPackages.contains(e.key)) e.key: e.value,
    };
    if (cleaned.length == current.length) return;
    state = AsyncData(cleaned);
    final saved = await ref
        .read(platformChannelServiceProvider)
        .blocking
        .setAppDailyLimits(cleaned);
    // CR-09: propaga l'esito reale del salvataggio (vedi setLimit).
    if (!saved) {
      developer.log(
        'setAppDailyLimits FAILED to persist cleanup '
        '(${current.length - cleaned.length} stale entries)',
        name: 'AppLimits',
        level: 1000,
      );
    }
  }
}

final appLimitsProvider =
    AsyncNotifierProvider<AppLimitsNotifier, Map<String, AppLimitConfig>>(
  AppLimitsNotifier.new,
);

/// Minuti di utilizzo oggi (foreground) per `packageName`. Ricomputato a
/// ogni rebuild del provider — invalidare per refresh. I consumer che
/// mostrano un timer in tempo reale (TodayLimitsCard) gestiscono il polling
/// internamente con un `Timer.periodic` + `ref.invalidate`.
///
/// Arrotondamento: round al minuto più vicino invece di floor. Il floor
/// sottrae fino a 59s per display, facendo sembrare l'utilizzo reale
/// sistematicamente minore del vero.
final usageTodayMinutesProvider =
    FutureProvider.family<int, String>((ref, packageName) async {
  final ms = await ref
      .read(platformChannelServiceProvider)
      .blocking
      .getUsageTodayMs(packageName);
  return (ms / 60000).round();
});

/// Utilizzo di OGGI per package, in millisecondi, in **una sola** chiamata
/// nativa.
///
/// Esiste perché ordinare una lista di ~150 app per tempo d'uso con
/// [usageTodayMinutesProvider] sarebbe un freeze, non una lentezza: quello è
/// una `family`, e ogni istanza chiama `getUsageTodayMs`, che lato Kotlin
/// rifà l'intera passata di `queryEvents` sulla giornata per poi indicizzare
/// una sola chiave e buttare via il resto. `getUsageStats` fa la stessa
/// passata UNA volta e ritorna tutti i package.
///
/// Deliberatamente NON riusa `periodUsageProvider`: quello è agganciato a
/// `selectedPeriodProvider`, cioè allo switcher Oggi/Settimana della
/// schermata Statistiche — l'ordinamento dei limiti cambierebbe da sotto in
/// base a cosa l'utente ha lasciato selezionato in un'altra schermata.
///
/// La mezzanotte è ancorata con `DateTime(y, m, d)` e non con
/// `subtract(Duration(days:))`, così il confine resta corretto anche a
/// cavallo dei cambi di ora legale (stessa convenzione di
/// `weeklyTopAppsProvider`).
final todayUsageMsByPackageProvider =
    FutureProvider<Map<String, int>>((ref) async {
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day);
  final list = await ref.read(platformChannelServiceProvider).blocking.getUsageStats(
        startMs: midnight.millisecondsSinceEpoch,
        endMs: now.millisecondsSinceEpoch,
      );
  return {for (final a in list) a.packageName: a.totalTimeMs};
});

/// Numero di bypass usati oggi per [packageName]. Usato dalla UI per
/// mostrare la pressione progressiva e dal motore di frizione.
final bypassCountTodayProvider =
    FutureProvider.family<int, String>((ref, packageName) async {
  return ref
      .read(platformChannelServiceProvider)
      .blocking
      .getBypassCountToday(packageName);
});
