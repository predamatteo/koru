import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';

/// Android ci lascia leggere il nome della rete Wi-Fi? (permesso di posizione
/// concesso E posizione accesa). Riletto a ogni ritorno in foreground: si
/// concede dalle Impostazioni di sistema.
final canReadWifiNameProvider = FutureProvider.autoDispose<bool>((ref) async {
  final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(listener.dispose);
  final status = await ref
      .watch(platformChannelServiceProvider)
      .permission
      .checkAllPermissions();
  return status.location;
});
