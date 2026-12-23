import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/koru_colors.dart';
import '../../../../core/di/providers.dart';
import '../../../../data/repositories/backup_repository.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../providers/app_personalization_provider.dart';
import '../../../providers/global_refresh.dart';
import '../../../providers/launcher_shortcuts_provider.dart';
import '../../../providers/launcher_swipe_actions_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/monochrome_provider.dart';
import '../../../providers/overlay_countdown_provider.dart';
import '../../../providers/reel_counts_provider.dart';
import '../../../providers/theme_provider.dart';

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  final platform = ref.watch(platformChannelServiceProvider);
  return BackupRepository(
    db: ref.watch(appDatabaseProvider),
    hive: ref.watch(hiveSettingsServiceProvider),
    blocking: platform.blocking,
    profileChannel: platform.profile,
  );
});

/// Salva in un file ciò che l'utente ha configurato, e lo riporta indietro.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  /// Esegue [action] e mostra l'esito che ritorna (`null` = annullato).
  Future<void> _run(Future<String?> Function(AppLocalizations) action) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String? message;
    try {
      message = await action(l10n);
    } on FormatException {
      message = l10n.backupInvalidFile;
    } catch (_) {
      message = l10n.backupFailed;
    }
    if (mounted) setState(() => _busy = false);
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<String?> _save(AppLocalizations l10n) async {
    final content = await ref.read(backupRepositoryProvider).export();
    final day = DateTime.now().toIso8601String().substring(0, 10);
    final saved = await ref
        .read(platformChannelServiceProvider)
        .backup
        .save(name: 'koru-$day.json', content: content);
    return saved ? l10n.backupSaved : null;
  }

  Future<String?> _restore(AppLocalizations l10n) async {
    final raw = await ref.read(platformChannelServiceProvider).backup.open();
    if (raw == null) return null;
    final r = await ref.read(backupRepositoryProvider).restore(raw);
    if (mounted) await _reload();
    return r.skippedProfiles == 0
        ? l10n.backupRestored(r.profiles, r.limits)
        : l10n.backupRestoredWithSkipped(
            r.profiles,
            r.limits,
            r.skippedProfiles,
          );
  }

  /// Le preferenze sono state scritte sotto i provider: si rileggono, e si
  /// ri-asseriscono sul nativo quelle che il motore di blocco tiene in copia.
  Future<void> _reload() async {
    ref
      ..invalidate(fontPreferenceProvider)
      ..invalidate(monochromeProvider)
      ..invalidate(localePreferenceProvider)
      ..invalidate(overlayCountdownProvider)
      ..invalidate(launcherShortcutsProvider)
      ..invalidate(launcherSwipeActionsProvider)
      ..invalidate(appPersonalizationProvider)
      ..invalidate(dailyReelLimitProvider);
    invalidateAllKoruData(ref);
    await ref
        .read(fontPreferenceProvider.notifier)
        .set(ref.read(fontPreferenceProvider));
    await ref
        .read(overlayCountdownProvider.notifier)
        .set(ref.read(overlayCountdownProvider));
    await ref.read(localePreferenceProvider.notifier).syncToNative();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const secondary = TextStyle(
      color: KoruColors.textSecondary,
      fontSize: 14,
      height: 1.45,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.backupBody, style: secondary),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy ? null : () => _run(_save),
            icon: const Icon(Icons.save_alt),
            label: Text(l10n.backupSave),
          ),
          const SizedBox(height: 32),
          Text(l10n.backupRestoreBody, style: secondary),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _run(_restore),
            icon: const Icon(Icons.folder_open),
            label: Text(l10n.backupRestore),
          ),
        ],
      ),
    );
  }
}
