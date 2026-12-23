import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../platform/permission_channel.dart';

/// Stato dei permessi, riletto a ogni ritorno in foreground: quasi tutti si
/// concedono dalle Impostazioni di sistema, fuori dall'app.
final permissionStatusProvider =
    FutureProvider.autoDispose<KoruPermissionStatus>((ref) {
      final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
      ref.onDispose(listener.dispose);
      return ref
          .watch(platformChannelServiceProvider)
          .permission
          .checkAllPermissions();
    });
