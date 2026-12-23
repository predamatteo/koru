import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'permission_status_provider.dart';

/// Android ci lascia leggere il nome della rete Wi-Fi? (permesso di posizione
/// concesso E posizione accesa).
final canReadWifiNameProvider = FutureProvider.autoDispose<bool>(
  (ref) async => (await ref.watch(permissionStatusProvider.future)).location,
);
