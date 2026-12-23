import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/koru_colors.dart';
import '../../core/di/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../platform/permission_channel.dart';
import '../providers/permission_status_provider.dart';

/// I permessi che Koru chiede, nell'ordine in cui conviene concederli.
enum KoruPermission {
  accessibility(required: true),
  usageStats(required: true),
  overlay(required: true),
  battery(required: false),
  notifications(required: false),
  notificationListener(required: false);

  const KoruPermission({required this.required});

  /// Senza, il blocco non funziona.
  final bool required;

  static final mandatory = values.where((p) => p.required).toList();
  static final optional = values.where((p) => !p.required).toList();

  bool isGranted(KoruPermissionStatus? s) => switch (this) {
    accessibility => s?.accessibility,
    usageStats => s?.usageStats,
    overlay => s?.overlay,
    battery => s?.batteryOptimizationIgnored,
    notifications => s?.notifications,
    notificationListener => s?.notificationListener,
  } ?? false;

  String title(AppLocalizations l10n) => switch (this) {
    accessibility => l10n.permAccessibility,
    usageStats => l10n.permUsageAccess,
    overlay => l10n.permOverlay,
    battery => l10n.permBattery,
    notifications => l10n.permNotifications,
    notificationListener => l10n.permNotificationListener,
  };

  String subtitle(AppLocalizations l10n) => switch (this) {
    accessibility => l10n.permAccessibilitySubtitle,
    usageStats => l10n.permUsageAccessSubtitle,
    overlay => l10n.permOverlaySubtitle,
    battery => l10n.permBatterySubtitle,
    notifications => l10n.permNotificationsSubtitle,
    notificationListener => l10n.permNotificationListenerSubtitle,
  };

  Future<void> request(PermissionChannel channel) => switch (this) {
    accessibility => channel.openAccessibilitySettings(),
    usageStats => channel.openUsageStatsSettings(),
    overlay => channel.openOverlaySettings(),
    battery => channel.requestDisableBatteryOptimization(),
    notifications => channel.requestNotificationPermission(),
    notificationListener => channel.openNotificationListenerSettings(),
  };
}

/// Le righe dei permessi con stato e pulsante "Concedi". Condivisa fra
/// onboarding e Impostazioni.
class PermissionList extends ConsumerWidget {
  const PermissionList({super.key, required this.permissions});

  final List<KoruPermission> permissions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(permissionStatusProvider).valueOrNull;
    return Column(
      children: [
        for (final p in permissions)
          _PermissionTile(
            permission: p,
            granted: p.isGranted(status),
            onGrant: () async {
              final container = ProviderScope.containerOf(
                context,
                listen: false,
              );
              await p.request(
                ref.read(platformChannelServiceProvider).permission,
              );
              // Il dialog runtime delle notifiche non sempre fa passare
              // l'Activity per onPause: il refresh su resume non basta.
              container.invalidate(permissionStatusProvider);
            },
          ),
      ],
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.permission,
    required this.granted,
    required this.onGrant,
  });

  final KoruPermission permission;
  final bool granted;
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        granted ? Icons.check_circle : Icons.radio_button_unchecked,
        color: granted ? KoruColors.success : KoruColors.textSecondary,
      ),
      title: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(permission.title(l10n)),
          if (permission.required && !granted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: KoruColors.secondaryContainer,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                l10n.permRequiredBadge,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: KoruColors.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
        ],
      ),
      subtitle: Text(permission.subtitle(l10n)),
      trailing: granted
          ? null
          : TextButton(onPressed: onGrant, child: Text(l10n.permGrant)),
    );
  }
}
