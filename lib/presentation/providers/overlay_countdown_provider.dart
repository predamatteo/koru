import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/hive_keys.dart';
import '../../core/di/providers.dart';

/// Durata minima del countdown dell'overlay di blocco, in secondi.
///
/// È un **pavimento**, non un valore assoluto: il native lo applica con un
/// `coerceAtLeast` sopra il countdown per-app-per-profilo e sopra l'override
/// della frizione progressiva dei limiti (15→30→60→120s). Alzarlo può solo
/// aggiungere attrito, mai toglierne — vedi `BlockedScreen` in
/// `OverlayView.kt`.
///
/// Il minimo esiste perché sotto gli 8 secondi l'overlay smette di essere una
/// pausa e torna a essere un pulsante: il tempo serve a rompere l'automatismo
/// che ha portato ad aprire l'app.
const int kOverlayCountdownMinSeconds = 8;

/// Default = minimo: chi non tocca l'impostazione vede esattamente il
/// comportamento che l'overlay aveva prima che esistesse.
const int kOverlayCountdownDefaultSeconds = kOverlayCountdownMinSeconds;

/// Tetto dello slider. Oltre il minuto il countdown non aggiunge più attrito
/// utile — l'utente mette giù il telefono o aspetta, e in entrambi i casi
/// l'impostazione ha già fatto il suo lavoro.
const int kOverlayCountdownMaxSeconds = 60;

/// Preferenza persistita in Hive (settings box) e rispecchiata nel native,
/// che non legge Hive dal processo di enforcement.
class OverlayCountdownNotifier extends Notifier<int> {
  @override
  int build() {
    final hive = ref.watch(hiveSettingsServiceProvider);
    final stored = hive.getInt(
      HiveKeys.settingsBox,
      HiveKeys.overlayCountdownSeconds,
      defaultValue: kOverlayCountdownDefaultSeconds,
    );
    return _clamp(stored);
  }

  Future<void> set(int seconds) async {
    final value = _clamp(seconds);
    final hive = ref.read(hiveSettingsServiceProvider);
    await hive.put(
      HiveKeys.settingsBox,
      HiveKeys.overlayCountdownSeconds,
      value,
    );
    state = value;
    // Propaga al processo di enforcement (non legge Hive). Fire-and-forget
    // come il font: un errore del channel non deve far fallire il salvataggio
    // della preferenza, e il valore viene ri-asserito al prossimo avvio da
    // `main.dart`.
    unawaited(
      ref
          .read(platformChannelServiceProvider)
          .profile
          .setOverlayCountdownSeconds(value)
          .catchError((_) {}),
    );
  }

  /// Il clamp vive qui e non solo nello slider: una preferenza scritta da una
  /// versione precedente (o un valore fuori scala arrivato da un restore) non
  /// deve poter portare il countdown sotto il minimo. Il native ri-clampa a
  /// sua volta — è lui che l'enforcement legge davvero.
  static int _clamp(int seconds) => seconds.clamp(
    kOverlayCountdownMinSeconds,
    kOverlayCountdownMaxSeconds,
  );
}

final overlayCountdownProvider =
    NotifierProvider<OverlayCountdownNotifier, int>(
      OverlayCountdownNotifier.new,
    );
