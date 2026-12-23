import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/koru_colors.dart';
import '../../../../core/constants/koru_locale.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../providers/locale_provider.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Text(
              'Koru',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontFamily: 'Orbitron',
                letterSpacing: 8,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.onboardingWelcomeTagline,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: KoruColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.onboardingWelcomeBody,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 40),
            // Accesa è la lingua che si sta leggendo, anche quando viene dal
            // sistema: finché non si tocca nulla, si continua a seguire quello.
            SegmentedButton<KoruLocale>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: KoruLocale.italian,
                  label: Text('Italiano'),
                ),
                ButtonSegment(
                  value: KoruLocale.english,
                  label: Text('English'),
                ),
              ],
              selected: {
                Localizations.localeOf(context).languageCode == 'it'
                    ? KoruLocale.italian
                    : KoruLocale.english,
              },
              onSelectionChanged: (s) =>
                  ref.read(localePreferenceProvider.notifier).set(s.single),
            ),
          ],
        ),
      ),
    );
  }
}
