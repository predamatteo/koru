part of 'profile_editor_screen.dart';

// Pezzi grafici dell'editor: qui solo presentazione, lo stato e le scritture
// restano in `_ProfileEditorScreenState`.

/// Modalità (blocca queste / solo queste) e numero di app in elenco.
class _AppsCard extends StatelessWidget {
  const _AppsCard({
    required this.blockingMode,
    required this.appsCount,
    required this.onModeChanged,
    required this.onConfigure,
    required this.onCustomizeOverlay,
  });

  final int blockingMode;
  final int appsCount;
  final ValueChanged<int> onModeChanged;

  /// `null` ⇒ prima bisogna salvare.
  final VoidCallback? onConfigure;

  /// `null` ⇒ niente da personalizzare, la riga non compare.
  final VoidCallback? onCustomizeOverlay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allow = blockingMode == BlockingMode.allowlist;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: BlockingMode.blocklist,
                label: Text(l10n.profileEditorModeBlock),
              ),
              ButtonSegment(
                value: BlockingMode.allowlist,
                label: Text(l10n.profileEditorModeAllow),
              ),
            ],
            selected: {blockingMode},
            onSelectionChanged: (s) => onModeChanged(s.first),
          ),
          const SizedBox(height: 12),
          Text(
            allow
                ? l10n.profileEditorModeAllowHint
                : l10n.profileEditorModeBlockHint,
            style: const TextStyle(
              color: KoruColors.textSecondary,
              fontSize: 13,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: allow
                      ? KoruColors.primary.withAlpha(40)
                      : KoruColors.dangerContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$appsCount',
                  style: TextStyle(
                    color: allow ? KoruColors.primary : KoruColors.danger,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  l10n.profileEditorAppsSelected,
                  style: const TextStyle(
                    color: KoruColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: KoruColors.primary,
                ),
                onPressed: onConfigure,
                child: Text(
                  l10n.profileEditorConfigure,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (onCustomizeOverlay != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onCustomizeOverlay,
                icon: const Icon(Icons.brush_outlined, size: 18),
                label: Text(l10n.overlayDesignerEntry),
              ),
            ),
        ],
      ),
    );
  }
}

/// Selettore del budget di skip. Chip discrete invece di uno slider: i valori
/// sono pochi e non sono equivalenti fra loro — "nessuno" e "illimitati" sono
/// due modi di bloccare, non due estremi di una scala continua, e su uno
/// slider sarebbero due posizioni indistinguibili dalle altre.
class _SkipAllowanceChips extends StatelessWidget {
  const _SkipAllowanceChips({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in SkipAllowance.options)
          ChoiceChip(
            label: Text(switch (option) {
              SkipAllowance.unlimited => l10n.profileEditorSkipsUnlimited,
              SkipAllowance.none => l10n.profileEditorSkipsNone,
              final n => '$n',
            }),
            selected: option == value,
            onSelected: (selected) {
              if (selected) onChanged(option);
            },
          ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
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
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padded = true});
  final Widget child;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: KoruColors.surface,
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      padding: padded ? const EdgeInsets.all(20) : EdgeInsets.zero,
      child: child,
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.emoji,
    required this.titleController,
    required this.onEmojiTap,
    required this.onTitleChanged,
  });

  final String emoji;
  final TextEditingController titleController;
  final VoidCallback onEmojiTap;
  final ValueChanged<String> onTitleChanged;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Row(
        children: [
          InkWell(
            onTap: onEmojiTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: KoruColors.primary.withAlpha(40),
                shape: BoxShape.circle,
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: titleController,
              onChanged: onTitleChanged,
              style: const TextStyle(
                color: KoruColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).profileEditorNameHint,
                hintStyle: const TextStyle(color: KoruColors.textSecondary),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCircles extends StatelessWidget {
  const _DayCircles({required this.dayFlags, required this.onToggle});
  final int dayFlags;
  final ValueChanged<int> onToggle;

  /// L'iniziale viene dall'abbreviazione tradotta del giorno, non da una
  /// lista fissa: in inglese sono M T W T F S S, in italiano L M M G V S D.
  /// Una tabella di iniziali separata sarebbe un secondo posto da tradurre e
  /// da tenere allineato a `dayShortLabel`.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < DayFlags.ordered.length; i++)
          _DayCircle(
            letter: l10n
                .dayShortLabel(DayFlags.ordered[i])
                .substring(0, 1)
                .toUpperCase(),
            selected: DayFlags.hasDay(dayFlags, DayFlags.ordered[i]),
            onTap: () => onToggle(DayFlags.ordered[i]),
          ),
      ],
    );
  }
}

class _DayCircle extends StatelessWidget {
  const _DayCircle({
    required this.letter,
    required this.selected,
    required this.onTap,
  });
  final String letter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? KoruColors.primary : KoruColors.surfaceElevated,
          shape: BoxShape.circle,
        ),
        child: Text(
          letter,
          style: TextStyle(
            color: selected ? KoruColors.onPrimary : KoruColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Toggle "All day": accende la fascia degenere 00:00 → 00:00 (vedi
/// [_allDaySlot]) e mette in sola lettura i campi orari sottostanti.
class _AllDayRow extends StatelessWidget {
  const _AllDayRow({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).profileEditorAllDayTitle,
                style: const TextStyle(
                  color: KoruColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context).profileEditorAllDaySubtitle,
                style: const TextStyle(
                  color: KoruColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

/// Silenzia notifiche, siti per adulti, browser illeggibili.
class _ExtrasCard extends ConsumerWidget {
  const _ExtrasCard({
    required this.extras,
    required this.isAllowlist,
    required this.onChanged,
  });

  final ProfileExtras extras;
  final bool isAllowlist;
  final ValueChanged<ProfileExtras> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // `true` mentre carica, per non far lampeggiare l'avviso.
    final hasAccess =
        ref.watch(permissionStatusProvider).valueOrNull?.notificationListener ??
        true;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row(
            l10n.profileEditorMuteTitle,
            l10n.profileEditorMuteSubtitle,
            extras.muteNotifications,
            (v) => extras.copyWith(muteNotifications: v),
          ),
          if (extras.muteNotifications && !hasAccess) ...[
            Text(
              l10n.profileEditorMuteNeedsAccess,
              style: const TextStyle(color: KoruColors.danger, fontSize: 13),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => ref
                    .read(platformChannelServiceProvider)
                    .permission
                    .openNotificationListenerSettings(),
                child: Text(l10n.permGrant),
              ),
            ),
          ],
          _row(
            l10n.profileEditorAdultTitle,
            l10n.profileEditorAdultSubtitle,
            extras.blockAdultSites,
            (v) => extras.copyWith(blockAdultSites: v),
          ),
          // In allowlist un browser non in elenco è già bloccato.
          if (!isAllowlist)
            _row(
              l10n.profileEditorBrowsersTitle,
              l10n.profileEditorBrowsersSubtitle,
              extras.blockUnsupportedBrowsers,
              (v) => extras.copyWith(blockUnsupportedBrowsers: v),
            ),
        ],
      ),
    );
  }

  Widget _row(
    String title,
    String subtitle,
    bool value,
    ProfileExtras Function(bool) next,
  ) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    value: value,
    onChanged: (v) => onChanged(next(v)),
    title: Text(
      title,
      style: const TextStyle(
        color: KoruColors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(color: KoruColors.textSecondary, fontSize: 12),
    ),
  );
}

/// Campo orario tonale (M3 Expressive): etichetta piccola + ora grande dentro
/// una superficie arrotondata.
///
/// Il fatto che sia una *superficie* e non testo nudo e' cio' che tiene in riga
/// la freccia e il bottone di rimozione: tutti i figli della Row hanno la stessa
/// altezza, quindi il centraggio verticale e' esatto sia con una fascia sola sia
/// con piu' fasce.
class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.time,
    required this.onTap,
  });
  final String label;
  final TimeOfDay time;

  /// `null` = campo in sola lettura (caso "tutto il giorno": l'orario 00:00
  /// resta visibile ma non si tocca, e' il toggle a governarlo).
  final VoidCallback? onTap;

  bool get _enabled => onTap != null;

  String _fmt() =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KoruColors.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 11),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: KoruColors.textSecondary,
                  fontSize: 11,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 2),
              // scaleDown: il font e la sua dimensione sono scelti dall'utente,
              // senza questo un font largo taglierebbe le cifre.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _fmt(),
                  maxLines: 1,
                  style: TextStyle(
                    color: _enabled
                        ? KoruColors.textPrimary
                        : KoruColors.textSecondary,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionSwitchRow extends StatelessWidget {
  const _SectionSwitchRow({
    required this.section,
    required this.value,
    required this.onChanged,
    this.impliedByFullBlock = false,
  });
  final BlockedSection section;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool impliedByFullBlock;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.fullName(AppLocalizations.of(context)),
                  style: TextStyle(
                    color: impliedByFullBlock
                        ? KoruColors.textSecondary
                        : KoruColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
                if (impliedByFullBlock)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      AppLocalizations.of(context).inAppContentAppFullyBlocked,
                      style: TextStyle(
                        color: KoruColors.textSecondary.withAlpha(180),
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _TimeSlotData {
  const _TimeSlotData({required this.from, required this.to});
  final TimeOfDay from;
  final TimeOfDay to;

  _TimeSlotData copyWith({TimeOfDay? from, TimeOfDay? to}) =>
      _TimeSlotData(from: from ?? this.from, to: to ?? this.to);
}

/// Helper per leggere il SSID corrente da dentro la UI profili senza
/// creare dipendenze pesanti fra screen e platform channel.
class ProfilesWifiHelper {
  static Future<String?> readCurrentSsid(WidgetRef ref) =>
      ref.read(platformChannelServiceProvider).blocking.getCurrentWifiSsid();

  /// Chiede ad Android l'accesso al nome della rete (permesso di posizione).
  static Future<bool> requestAccess(WidgetRef ref) => ref
      .read(platformChannelServiceProvider)
      .permission
      .requestLocationPermission();
}

/// Avviso mostrato quando il profilo ha un vincolo Wi-Fi che Android non ci
/// lascia verificare: senza, il vincolo verrebbe ignorato in silenzio.
class WifiAccessWarning extends ConsumerWidget {
  const WifiAccessWarning({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `true` mentre carica: niente lampo dell'avviso a chi è già a posto.
    if (ref.watch(canReadWifiNameProvider).valueOrNull ?? true) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profileEditorWifiPermissionWarning,
            style: const TextStyle(
              color: KoruColors.danger,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          TextButton(
            onPressed: () async {
              await ProfilesWifiHelper.requestAccess(ref);
              if (context.mounted) ref.invalidate(canReadWifiNameProvider);
            },
            child: Text(l10n.profileEditorWifiPermissionAction),
          ),
        ],
      ),
    );
  }
}
