import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/koru_colors.dart';
import '../../../core/constants/layout.dart';
import '../../../domain/entities/statistics_period.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../platform/blocking_channel.dart';
import '../../l10n/model_labels.dart';
import '../../providers/app_list_provider.dart';
import '../../providers/screen_time_provider.dart';
import '../../providers/statistics_providers.dart';
import '../../widgets/koru_pull_to_refresh.dart';
import 'widgets/achievements_grid.dart';

part 'statistics_widgets.dart';

/// Durata delle transizioni di layout (una card che entra o esce, un testo che
/// cambia). Corta di proposito: deve smussare il salto, non farsi guardare.
const Duration _kMorph = Duration(milliseconds: 240);

/// Durata del "conteggio" dei tempi verso il nuovo valore. Più lunga della
/// morph: è l'animazione che porta l'informazione, e su cifre che cambiano di
/// ore intere sotto i 400ms si legge di nuovo come uno scatto.
const Duration _kCount = Duration(milliseconds: 420);

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWeek = ref.watch(selectedPeriodProvider) == StatisticsPeriod.week;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).tabStats),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: KoruPullToRefresh(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, kBottomNavClearance),
          children: [
            const _PeriodSwitcher(),
            // Navigazione giorno per giorno: solo nella vista "Today". Nella
            // settimana lo stesso mestiere lo fa già il grafico per-giorno.
            _AnimatedSlot(
              visible: !isWeek,
              child: const Padding(
                padding: EdgeInsets.only(top: 10),
                child: _DayNavigator(),
              ),
            ),
            const SizedBox(height: 16),
            const _ScreenTimeCard(),
            const SizedBox(height: 16),
            // Drill-down per-giorno: visibile solo nella vista settimana,
            // dove ha senso confrontare i singoli giorni.
            _AnimatedSlot(
              visible: isWeek,
              child: const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: _WeeklyUsageChart(),
              ),
            ),
            const _TopAppsCard(),
            const SizedBox(height: 16),
            const _InterventionsCard(),
            const SizedBox(height: 16),
            const AchievementsGrid(),
          ],
        ),
      ),
    );
  }
}

/// Slot che si apre e si chiude invece di apparire e sparire di colpo.
///
/// Dentro una `ListView` togliere un figlio fa saltare in su tutto quello che
/// sta sotto nello stesso frame: è metà dello "scatto" che si sente passando
/// da Today a This week. Qui l'altezza viene animata ([AnimatedSize], che
/// clippa il contenuto mentre si richiude) e il contenuto sfuma
/// ([AnimatedSwitcher]).
class _AnimatedSlot extends StatelessWidget {
  const _AnimatedSlot({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: _kMorph,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: _kMorph,
        child: visible
            ? child
            // `width: double.infinity` e non `SizedBox.shrink()`: a larghezza
            // zero la ListView non avrebbe più un vincolo orizzontale da dare
            // al figlio che entra, e la card comparirebbe alla sua larghezza
            // intrinseca prima di allargarsi.
            : const SizedBox(width: double.infinity, key: ValueKey('empty')),
      ),
    );
  }
}

/// Testo di una durata che **conta** verso il nuovo valore invece di saltarci.
///
/// È il punto in cui si vedeva di più lo scatto del cambio periodo: da "2h
/// 10m" a "14h 3m" in un frame. `TweenAnimationBuilder` riparte dal valore
/// corrente ogni volta che `end` cambia, quindi funziona anche se il dato
/// arriva in due tempi (valore vecchio → nuovo) come fanno i provider durante
/// il reload.
class _AnimatedDurationText extends StatelessWidget {
  const _AnimatedDurationText(this.ms, {required this.style});

  final int ms;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: ms.toDouble()),
      duration: _kCount,
      curve: Curves.easeOutCubic,
      builder: (_, value, _) => Text(_fmtDurationMs(value.round()), style: style),
    );
  }
}

// ─── Day navigator (vista Today) ────────────────────────────────────────────

/// `‹ Yesterday ›`: sposta l'intera schermata su un giorno passato.
///
/// Si ferma a [StatisticsPeriod.maxDaysBack] perché oltre quella soglia
/// UsageStatsManager non ha più eventi e lo screen-time tornerebbe zero — che
/// l'utente leggerebbe come "quel giorno non ho usato niente" invece che come
/// "questo dato non esiste più". Meglio una freccia spenta.
class _DayNavigator extends ConsumerWidget {
  const _DayNavigator();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final offset = ref.watch(selectedDayOffsetProvider);
    void go(int delta) =>
        ref.read(selectedDayOffsetProvider.notifier).state = offset + delta;

    return Container(
      decoration: BoxDecoration(
        color: KoruColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          _NavArrow(
            icon: Icons.chevron_left,
            tooltip: l10n.statsPreviousDay,
            onTap: offset < StatisticsPeriod.maxDaysBack
                ? () => go(1)
                : null,
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: _kMorph,
              child: Text(
                _dayLabel(_dayStartMsBack(offset), l10n),
                key: ValueKey(offset),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: KoruColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          _NavArrow(
            icon: Icons.chevron_right,
            tooltip: l10n.statsNextDay,
            onTap: offset > 0 ? () => go(-1) : null,
          ),
          // Via di ritorno diretta: da sei giorni indietro servirebbero sei
          // tap sulla freccia. Compare solo quando c'è qualcosa da annullare,
          // e allargando la riga invece di apparirci dentro di colpo.
          AnimatedSize(
            duration: _kMorph,
            curve: Curves.easeOutCubic,
            child: offset > 0
                ? _TodayButton(
                    onTap: () => ref
                        .read(selectedDayOffsetProvider.notifier)
                        .state = 0,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _TodayButton extends StatelessWidget {
  const _TodayButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, right: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.today_outlined,
                size: 15,
                color: KoruColors.primary,
              ),
              const SizedBox(width: 5),
              Text(
                AppLocalizations.of(context).statsPeriodToday,
                style: const TextStyle(
                  color: KoruColors.primary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 22),
      color: KoruColors.primary,
      // Spenta e non nascosta: la freccia che sparisce sposta l'etichetta.
      disabledColor: KoruColors.textSecondary.withAlpha(70),
    );
  }
}

// ─── Period switcher (Today / Week) ─────────────────────────────────────────

class _PeriodSwitcher extends ConsumerWidget {
  const _PeriodSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(selectedPeriodProvider);
    return Container(
      decoration: BoxDecoration(
        color: KoruColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (final p in StatisticsPeriod.values)
            Expanded(
              child: _PeriodPill(
                label: p.label(AppLocalizations.of(context)),
                selected: p == period,
                onTap: () {
                  ref.read(selectedPeriodProvider.notifier).state = p;
                  // Cambiare periodo azzera sia il giorno selezionato dal
                  // grafico sia la navigazione indietro: una selezione
                  // "appiccicata" sarebbe confondente, e soprattutto la
                  // settimana non è navigabile — restare a offset 3 vorrebbe
                  // dire mostrare una finestra che nessun comando può più
                  // spostare.
                  ref.read(selectedStatsDayProvider.notifier).state = null;
                  ref.read(selectedDayOffsetProvider.notifier).state = 0;
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? KoruColors.surfaceElevated : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? KoruColors.textPrimary
                  : KoruColors.textSecondary,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Screen time card ───────────────────────────────────────────────────────
