import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/koru_colors.dart';
import '../../../../data/repositories/preset_repository.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../l10n/model_labels.dart';
import '../../../providers/app_list_provider.dart';
import '../../../providers/preset_provider.dart';
import '../../../providers/profile_providers.dart';

/// Profili pronti da accendere. "Acceso" non è stato di questa pagina: è il
/// profilo che esiste davvero nel database, quindi l'interruttore resta giusto
/// tornando indietro o riaprendo l'app a metà.
class PresetsPage extends ConsumerStatefulWidget {
  const PresetsPage({super.key});

  @override
  ConsumerState<PresetsPage> createState() => _PresetsPageState();
}

class _PresetsPageState extends ConsumerState<PresetsPage> {
  /// Un secondo tocco mentre il primo scrive creerebbe un doppione.
  final _busy = <int>{};

  Future<void> _set(KoruPreset preset, bool on) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy.add(preset.presetId));
    try {
      final profiles = ref.read(profileRepositoryProvider);
      final existing = await ref.read(profilesProvider.future);
      for (final p in existing) {
        if (p.data.presetId == preset.presetId) {
          await profiles.deleteProfile(p.data.id);
        }
      }
      if (on) {
        await ref
            .read(presetRepositoryProvider)
            .apply(preset, title: preset.localizedTitle(l10n));
      }
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.onboardingPresetError)),
      );
    }
    if (mounted) setState(() => _busy.remove(preset.presetId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final active = {
      for (final p in ref.watch(profilesProvider).valueOrNull ?? const [])
        if (p.data.isEnabled) p.data.presetId,
    };
    final apps = ref.watch(installedAppsProvider).valueOrNull;
    final labels = apps == null
        ? null
        : {for (final a in apps) a.packageName: a.label};

    return ref
        .watch(allPresetsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.onboardingPresetError),
                TextButton(
                  onPressed: () => ref.invalidate(allPresetsProvider),
                  child: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
          data: (presets) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                l10n.onboardingPresetsTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.onboardingPresetsBody,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: KoruColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              for (final preset in presets)
                _PresetCard(
                  preset: preset,
                  installedLabels: labels,
                  active: active.contains(preset.presetId),
                  onChanged: _busy.contains(preset.presetId)
                      ? null
                      : (on) => _set(preset, on),
                ),
            ],
          ),
        );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.preset,
    required this.installedLabels,
    required this.active,
    required this.onChanged,
  });

  final KoruPreset preset;

  /// `null` finché l'elenco delle app non è arrivato.
  final Map<String, String>? installedLabels;
  final bool active;
  final ValueChanged<bool>? onChanged;

  Color get _color {
    final hex = preset.colorHex.replaceFirst('#', '');
    return Color(0xFF000000 | int.parse(hex, radix: 16));
  }

  String _apps(AppLocalizations l10n) {
    final labels = installedLabels;
    if (labels == null) {
      return l10n.onboardingPresetAppsCount(preset.blockedPackages.length);
    }
    final names = [
      for (final p in preset.blockedPackages) ?labels[p],
    ];
    return names.isEmpty ? l10n.onboardingPresetNoApps : names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final iv = preset.intervals.first;
    final hours =
        '${formatMinutesOfDay(iv.fromMinutes)}–${formatMinutesOfDay(iv.toMinutes)}';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.all(16),
        value: active,
        onChanged: onChanged,
        secondary: CircleAvatar(
          backgroundColor: _color.withValues(alpha: 0.2),
          radius: 24,
          child: Text(preset.emoji, style: const TextStyle(fontSize: 20)),
        ),
        title: Text(preset.localizedTitle(l10n)),
        subtitle: Text(
          '$hours · ${l10n.daysLabel(preset.dayFlags)}\n${_apps(l10n)}',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: KoruColors.textSecondary),
        ),
      ),
    );
  }
}
