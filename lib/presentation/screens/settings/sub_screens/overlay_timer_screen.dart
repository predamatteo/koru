import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/koru_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../providers/overlay_countdown_provider.dart';
import '../../../widgets/koru_pull_to_refresh.dart';
import '../../../widgets/unlock_challenge_dialog.dart';

/// Durata del countdown dell'overlay di blocco: quanto tempo passa prima che
/// "Apri lo stesso" diventi toccabile.
///
/// L'impostazione è un **pavimento**, non un valore assoluto. Il native la
/// applica con un massimo fra questa e il countdown già previsto per quel
/// blocco, quindi la frizione progressiva dei limiti (15→30→60→120s) resta
/// intatta: alzare lo slider può solo aggiungere attesa, mai toglierne.
///
/// Come ovunque in Koru, **solo la direzione che indebolisce è gateata**:
/// allungare il countdown è gratis, accorciarlo passa dalla sfida di sblocco.
class OverlayTimerScreen extends ConsumerStatefulWidget {
  const OverlayTimerScreen({super.key});

  @override
  ConsumerState<OverlayTimerScreen> createState() => _OverlayTimerScreenState();
}

class _OverlayTimerScreenState extends ConsumerState<OverlayTimerScreen> {
  /// Valore mostrato mentre il dito è sullo slider. Nullo = nessun trascinamento
  /// in corso, si mostra quello salvato. Serve perché il commit (e l'eventuale
  /// sfida) avviene solo a fine gesto: chiedere il puzzle a ogni frame del drag
  /// sarebbe illeggibile, e salvare a ogni frame scriverebbe su Hive e sul
  /// channel decine di volte per una singola regolazione.
  int? _draft;

  Future<void> _commit(int seconds) async {
    final saved = ref.read(overlayCountdownProvider);
    if (seconds == saved) {
      setState(() => _draft = null);
      return;
    }
    if (seconds < saved) {
      final l10n = AppLocalizations.of(context);
      final granted = await requireUnlockChallenge(
        context,
        ref,
        action: l10n.overlayTimerActionShorten,
      );
      if (!granted) {
        // Sfida rifiutata o annullata: lo slider torna dov'era. Senza questo
        // reset resterebbe visivamente sul valore più basso pur non essendo
        // stato salvato nulla — sembrerebbe applicato.
        if (mounted) setState(() => _draft = null);
        return;
      }
    }
    await ref.read(overlayCountdownProvider.notifier).set(seconds);
    if (mounted) setState(() => _draft = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(overlayCountdownProvider);
    final shown = _draft ?? saved;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.overlayTimerTitle)),
      body: KoruPullToRefresh(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: KoruColors.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        color: KoruColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.overlayTimerHeadline(shown),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.overlayTimerExplainer,
                    style: const TextStyle(
                      color: KoruColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            _SectionTitle(l10n.overlayTimerHowLong),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              decoration: BoxDecoration(
                color: KoruColors.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.overlayTimerSeconds(shown),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: KoruColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Slider(
                    value: shown.toDouble(),
                    min: kOverlayCountdownMinSeconds.toDouble(),
                    max: kOverlayCountdownMaxSeconds.toDouble(),
                    divisions:
                        kOverlayCountdownMaxSeconds -
                        kOverlayCountdownMinSeconds,
                    label: l10n.overlayTimerSeconds(shown),
                    onChanged: (v) => setState(() => _draft = v.round()),
                    onChangeEnd: (v) => _commit(v.round()),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.overlayTimerSeconds(kOverlayCountdownMinSeconds),
                        style: const TextStyle(
                          color: KoruColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        l10n.overlayTimerSeconds(kOverlayCountdownMaxSeconds),
                        style: const TextStyle(
                          color: KoruColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.overlayTimerFloorNote(kOverlayCountdownMinSeconds),
              style: const TextStyle(
                color: KoruColors.textSecondary,
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        color: KoruColors.primary.withAlpha(220),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    ),
  );
}
