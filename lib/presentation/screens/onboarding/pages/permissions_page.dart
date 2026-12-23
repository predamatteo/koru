import 'package:flutter/material.dart';

import '../../../../core/constants/koru_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../widgets/permission_list.dart';

/// I tre permessi senza cui Koru non blocca nulla, e a parte — chiusi — quelli
/// che possono aspettare: sei richieste tutte insieme sembrano sei ostacoli.
class PermissionsPage extends StatelessWidget {
  const PermissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          l10n.permissionsTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.onboardingPermissionsIntro,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: KoruColors.textSecondary),
        ),
        const SizedBox(height: 24),
        PermissionList(permissions: KoruPermission.mandatory),
        const SizedBox(height: 16),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          title: Text(l10n.onboardingPermissionsOptional),
          children: [PermissionList(permissions: KoruPermission.optional)],
        ),
      ],
    );
  }
}
