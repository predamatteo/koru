import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/koru_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../providers/permission_status_provider.dart';
import '../../../widgets/koru_pull_to_refresh.dart';
import '../../../widgets/permission_list.dart';

/// Gestione permessi post-onboarding.
class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.permissionsTitle)),
      body: KoruPullToRefresh(
        onRefresh: () async => ref.refresh(permissionStatusProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.permissionsIntro,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: KoruColors.textSecondary),
            ),
            const SizedBox(height: 16),
            const PermissionList(permissions: KoruPermission.values),
          ],
        ),
      ),
    );
  }
}
