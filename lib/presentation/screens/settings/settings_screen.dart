import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/koru_colors.dart';
import '../../../core/constants/koru_locale.dart';
import '../../../core/constants/layout.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../providers/locale_provider.dart';
import '../../providers/overlay_countdown_provider.dart';
import '../../providers/monochrome_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/koru_pull_to_refresh.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localePreferenceProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabSettings),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: KoruPullToRefresh(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, kBottomNavClearance),
          children: [
            _Section(
              label: l10n.settingsSectionAppearance,
              children: [
                _Tile(
                  icon: Icons.translate_outlined,
                  title: l10n.languageTitle,
                  value: _localeLabel(locale, l10n),
                  onTap: () => context.push('/settings/language'),
                ),
                _Tile(
                  icon: Icons.text_fields_outlined,
                  title: l10n.fontTitle,
                  value: ref.watch(fontPreferenceProvider).displayName,
                  onTap: () => context.push('/settings/font'),
                ),
                _SwitchTile(
                  icon: Icons.invert_colors_outlined,
                  title: l10n.monochromeTitle,
                  value: ref.watch(monochromeProvider),
                  onChanged: (v) =>
                      ref.read(monochromeProvider.notifier).setEnabled(v),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              label: l10n.settingsSectionLauncher,
              children: [
                _Tile(
                  icon: Icons.home_outlined,
                  title: l10n.settingsSetAsDefault,
                  onTap: () => context.push('/settings/launcher'),
                ),
                _Tile(
                  icon: Icons.apps_outlined,
                  title: l10n.settingsAppPersonalization,
                  onTap: () => context.push('/settings/app-personalization'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              label: l10n.settingsSectionDiscipline,
              children: [
                _Tile(
                  icon: Icons.shield_outlined,
                  title: l10n.strictModeTitle,
                  onTap: () => context.push('/settings/strict-mode'),
                ),
                _Tile(
                  icon: Icons.psychology_outlined,
                  title: l10n.unlockChallengeTitle,
                  onTap: () => context.push('/settings/unlock-challenge'),
                ),
                _Tile(
                  icon: Icons.hourglass_bottom_outlined,
                  title: l10n.appLimitsTitle,
                  onTap: () => context.push('/settings/app-limits'),
                ),
                _Tile(
                  icon: Icons.timer_outlined,
                  title: l10n.overlayTimerTitle,
                  value: l10n.overlayTimerSeconds(
                    ref.watch(overlayCountdownProvider),
                  ),
                  onTap: () => context.push('/settings/overlay-timer'),
                ),
                _Tile(
                  icon: Icons.notifications_off_outlined,
                  title: l10n.notificationFilterTitle,
                  onTap: () => context.push('/settings/notification-filter'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              label: l10n.settingsSectionPermissions,
              children: [
                _Tile(
                  icon: Icons.verified_user_outlined,
                  title: l10n.permissionsTitle,
                  onTap: () => context.push('/settings/permissions'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              label: l10n.settingsSectionAbout,
              children: [
                _Tile(
                  icon: Icons.save_alt_outlined,
                  title: l10n.backupTitle,
                  onTap: () => context.push('/settings/backup'),
                ),
                _Tile(
                  icon: Icons.info_outline,
                  title: l10n.aboutTitle,
                  onTap: () => context.push('/settings/about'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // In fondo e da sola: da quando spegnere lo strict mode passa dalla
            // sfida a memoria, il codice settimanale non è più "l'altro modo di
            // uscire" ma la rete di sicurezza per quando la sfida non è
            // percorribile. Tenerla accanto a Strict mode la rimetterebbe sulla
            // strada di chi sta solo cercando di allentare qualcosa.
            _Section(
              label: l10n.settingsSectionEmergency,
              children: [
                _Tile(
                  icon: Icons.medical_services_outlined,
                  title: l10n.backdoorTitle,
                  onTap: () => context.push('/settings/backdoor'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Endonimi per le lingue (vedi `LanguageScreen._label`): la tile deve dire
  /// la stessa cosa che l'utente ha scelto nel picker.
  String _localeLabel(KoruLocale locale, AppLocalizations l10n) =>
      switch (locale) {
        KoruLocale.system => l10n.languageSystemDefault,
        KoruLocale.italian => 'Italiano',
        KoruLocale.english => 'English',
      };
}

/// Section container: uppercase accent label + grouped card con i tile.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Text(
            label.toUpperCase(),
            style: TextStyle(
              color: KoruColors.primary.withAlpha(220),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: KoruColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 52),
                    child: Container(
                      height: 1,
                      color: KoruColors.outline,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Tile standard: icona leading verde, titolo, opzionale valore + chevron.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String title;

  /// Valore corrente mostrato prima del chevron (es. la lingua scelta).
  /// `null` ⇒ la tile è solo un link, come tutte le altre.
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: KoruColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: KoruColors.textPrimary,
                  fontSize: 15,
                ),
              ),
            ),
            if (value != null) ...[
              Flexible(
                child: Text(
                  value!,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: KoruColors.textSecondary.withAlpha(200),
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(
              Icons.chevron_right,
              size: 18,
              color: KoruColors.textSecondary.withAlpha(140),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tile con Switch trailing (niente chevron).
class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(icon, size: 20, color: KoruColors.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: KoruColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
