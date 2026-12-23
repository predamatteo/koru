import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/day_flags.dart';
import '../../../core/constants/koru_colors.dart';
import '../../../core/constants/layout.dart';
import '../../../core/constants/profile_types.dart';
import '../../../core/di/providers.dart';
import '../../../domain/entities/blocked_section.dart';
import '../../../domain/entities/schedule_coverage.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../providers/wifi_access_provider.dart';
import '../../l10n/model_labels.dart';
import '../../providers/achievements_provider.dart';
import '../../providers/profile_providers.dart';
import '../../widgets/koru_pull_to_refresh.dart';
import '../../widgets/unlock_challenge_dialog.dart';

class ProfileEditorScreen extends ConsumerStatefulWidget {
  const ProfileEditorScreen({super.key, this.profileId});
  final int? profileId;

  bool get isNew => profileId == null;

  @override
  ConsumerState<ProfileEditorScreen> createState() =>
      _ProfileEditorScreenState();
}

/// Set minimo di emoji adatte a profili.
const List<String> _emojiPalette = [
  '🌿',
  '🌅',
  '🌙',
  '🧠',
  '💼',
  '🎯',
  '📚',
  '🏃',
  '🧘',
  '🛌',
  '☕',
  '🔕',
];

/// Fascia degenere 00:00 → 00:00.
///
/// Non serve alcun flag dedicato per "tutto il giorno": la convenzione
/// `from == to` significa gia' "24h, sempre attivo" su *entrambi* i runtime
/// (`ScheduleUtils.isNowInRange` lato Dart, `BlockPolicyEvaluator.isNowInInterval`
/// lato Kotlin). Passare di qui, invece di salvare zero intervalli, tiene
/// acceso `ProfileType.time` e rende la scelta esplicita in DB.
const _allDaySlot = _TimeSlotData(
  from: TimeOfDay(hour: 0, minute: 0),
  to: TimeOfDay(hour: 0, minute: 0),
);

/// Fascia di partenza di un profilo nuovo, e quella riproposta quando l'utente
/// spegne "tutto il giorno" senza averne mai impostata una propria.
const _defaultSlot = _TimeSlotData(
  from: TimeOfDay(hour: 9, minute: 0),
  to: TimeOfDay(hour: 17, minute: 0),
);

class _ProfileEditorScreenState extends ConsumerState<ProfileEditorScreen> {
  final _titleController = TextEditingController();
  String _emoji = '🌿';
  int _dayFlags = DayFlags.allDays;
  int _blockingMode = BlockingMode.blocklist;
  int _typeCombinations = ProfileType.time;

  /// "Tutto il giorno" e' un'opzione, non il punto di partenza: un profilo
  /// nuovo nasce con la fascia 09:00-17:00.
  bool _allDay = false;
  List<_TimeSlotData> _slots = [_defaultSlot];

  /// Fasce dell'utente messe da parte mentre "tutto il giorno" e' acceso, per
  /// restituirle intatte se lo rispegne senza uscire dall'editor.
  List<_TimeSlotData>? _slotsBeforeAllDay;
  bool _timeEnabled = true;
  bool _loaded = false;
  List<String> _wifiSsids = const [];
  Set<BlockedSection> _blockedSections = {};
  Set<String> _fullyBlockedPkgs = const {};
  int _appsCount = 0;

  /// Serve solo a decidere se la cancellazione deve passare dalla sfida di
  /// sblocco: cancellare un profilo ACCESO è a tutti gli effetti spegnerlo.
  bool _isEnabled = false;

  /// Skip ("Apri comunque") concessi per sessione di blocco: -1 illimitati
  /// (default storico), 0 nessuno = blocco permanente, >0 il massimo.
  int _skipAllowance = SkipAllowance.unlimited;

  /// Valore con cui il profilo è stato caricato: serve a capire la DIREZIONE
  /// del cambiamento al salvataggio — alzarlo indebolisce la protezione e
  /// passa dalla sfida di sblocco, abbassarlo è gratis.
  int _loadedSkipAllowance = SkipAllowance.unlimited;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting(int id) async {
    if (_loaded) return;
    // refresh forzato: profileByIdProvider e' un FutureProvider cached, quindi
    // senza ricaricare esplicitamente l'editor riaperto dopo un save vedrebbe
    // lo snapshot precedente (intervals di prima dell'aggiunta slot, ecc.)
    // e un successivo salvataggio sovrascriverebbe i dati freschi in DB.
    final profile = await ref.refresh(profileByIdProvider(id).future);
    if (profile == null || !mounted) return;
    final wifis = await ref
        .read(profileRepositoryProvider)
        .getWifisForProfile(id);
    if (!mounted) return;

    // Carica le sezioni in-app dalle relations del profilo. Includiamo anche
    // le app interamente bloccate: per quelle le sezioni vengono
    // auto-popolate (vedi ProfileRepository.setAppsForProfile) e la UI le
    // mostra come ON + disabled, per comunicare che sono "implicate" dal
    // blocco totale.
    final sections = <BlockedSection>{};
    final fullyBlocked = <String>{};
    for (final rel in profile.apps) {
      if (rel.isEnabled) fullyBlocked.add(rel.packageName);
      sections.addAll(BlockedSection.decodeSet(rel.blockedSectionsJson));
    }
    final appsCount = profile.apps.where((a) => a.isEnabled).length;

    setState(() {
      _loaded = true;
      _isEnabled = profile.isEnabled;
      _titleController.text = profile.title;
      _emoji = profile.emoji == 'NoIcon' ? '🌿' : profile.emoji;
      _skipAllowance = profile.skipAllowance;
      _loadedSkipAllowance = profile.skipAllowance;
      _dayFlags = profile.dayFlags;
      _blockingMode = profile.blockingMode;
      _typeCombinations = profile.typeCombinations;
      _timeEnabled = ProfileType.hasType(_typeCombinations, ProfileType.time);
      if (profile.intervals.isNotEmpty) {
        _slots = [
          for (final iv in profile.intervals)
            _TimeSlotData(
              from: TimeOfDay(
                hour: iv.fromMinutes ~/ 60,
                minute: iv.fromMinutes % 60,
              ),
              to: TimeOfDay(
                hour: iv.toMinutes ~/ 60,
                minute: iv.toMinutes % 60,
              ),
            ),
        ];
        // Una sola fascia con from == to e' esattamente cio' che scrive il
        // toggle: riaprendo l'editor deve ripresentarsi come "tutto il giorno",
        // non come una finestra 00:00-00:00 da modificare.
        _allDay = _slots.length == 1 && _slots.first.from == _slots.first.to;
        _slotsBeforeAllDay = null;
      } else {
        // Nessun intervallo salvato: il profilo non ha vincolo orario e non e'
        // il caso "tutto il giorno" — mostriamo le fasce editabili.
        _allDay = false;
        _slots = [_defaultSlot];
      }
      _wifiSsids = wifis;
      _blockedSections = sections;
      _fullyBlockedPkgs = fullyBlocked;
      _appsCount = appsCount;
      // Dal DB, non da `_slots`: se il vincolo orario non ha fasce salvate,
      // `_slots` contiene la fascia di default solo per la UI.
      _loadedCoverage = ScheduleCoverage(
        dayFlags: profile.dayFlags,
        timeEnabled: _timeEnabled,
        intervals: [
          for (final iv in profile.intervals)
            (from: iv.fromMinutes, to: iv.toMinutes),
        ],
      );
    });
  }

  /// Giorni/fasce con cui il profilo è stato caricato. Stessa funzione di
  /// [_loadedSkipAllowance]: dà la direzione del cambiamento al salvataggio.
  ScheduleCoverage? _loadedCoverage;

  ScheduleCoverage _currentCoverage() => ScheduleCoverage(
    dayFlags: _dayFlags,
    timeEnabled: _timeEnabled,
    intervals: [
      if (_timeEnabled)
        for (final s in _slots)
          (
            from: s.from.hour * 60 + s.from.minute,
            to: s.to.hour * 60 + s.to.minute,
          ),
    ],
  );

  Future<void> _addCurrentWifi() async {
    var ssid = await ProfilesWifiHelper.readCurrentSsid(ref);
    if (ssid == null && mounted && await ProfilesWifiHelper.requestAccess(ref)) {
      if (!mounted) return;
      ref.invalidate(canReadWifiNameProvider);
      ssid = await ProfilesWifiHelper.readCurrentSsid(ref);
    }
    if (ssid == null || ssid.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).profileEditorWifiSsidReadFailed,
            ),
          ),
        );
      }
      return;
    }
    if (_wifiSsids.contains(ssid)) return;
    await _applyWifis([..._wifiSsids, ssid]);
  }

  /// Il vincolo Wi-Fi RESTRINGE il profilo (attivo solo su quelle reti),
  /// quindi la direzione è controintuitiva: aggiungere il primo SSID, o
  /// toglierne uno lasciandone altri, indebolisce; aggiungerne uno a una
  /// lista non vuota o togliere l'ultimo rafforza.
  static bool _wifiChangeWeakens(List<String> from, List<String> to) {
    if (to.isEmpty) return false;
    if (from.isEmpty) return true;
    return !to.toSet().containsAll(from);
  }

  /// Unico punto di scrittura dei Wi-Fi: sfida nel verso che allenta un
  /// profilo acceso, poi persistenza immediata (il profilo esiste già).
  Future<void> _applyWifis(List<String> next) async {
    if (!widget.isNew &&
        _isEnabled &&
        _wifiChangeWeakens(_wifiSsids, next)) {
      final granted = await requireUnlockChallenge(
        context,
        ref,
        action: AppLocalizations.of(context).profileEditorActionNarrowWifi,
      );
      if (!granted || !mounted) return;
    }
    setState(() => _wifiSsids = next);
    if (!widget.isNew && widget.profileId != null) {
      await ref
          .read(profileRepositoryProvider)
          .setWifisForProfile(widget.profileId!, _wifiSsids);
    }
  }

  Future<void> _addManualWifi() async {
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profileEditorAddWifiTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.profileEditorAddWifiHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l10n.commonAdd),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    if (_wifiSsids.contains(result)) return;
    if (!mounted) return;
    await _applyWifis([..._wifiSsids, result]);
  }

  Future<void> _removeWifi(String ssid) =>
      _applyWifis(_wifiSsids.where((s) => s != ssid).toList());

  Future<void> _toggleSection(BlockedSection s, bool on) async {
    // Sbloccare una sezione su un profilo acceso allenta la protezione: passa
    // dalla sfida come lo spegnimento del profilo. Bloccarla è gratis.
    if (!on && _isEnabled && !widget.isNew) {
      final granted = await requireUnlockChallenge(
        context,
        ref,
        action: AppLocalizations.of(context).profileEditorActionUnblockSection,
      );
      if (!granted || !mounted) return;
    }
    setState(() {
      if (on) {
        _blockedSections = {..._blockedSections, s};
      } else {
        _blockedSections = {..._blockedSections}..remove(s);
      }
    });
    // Persist immediato solo se profilo esistente.
    if (!widget.isNew && widget.profileId != null) {
      await _persistSectionsForPackage(s.packageName);
    }
  }

  /// Aggiorna o crea la relation per `packageName` con il subset
  /// corrente di [BlockedSection] rilevanti per quel package.
  Future<void> _persistSectionsForPackage(String packageName) async {
    await ref
        .read(profileRepositoryProvider)
        .setBlockedSections(
          widget.profileId!,
          packageName,
          _blockedSections.where((s) => s.packageName == packageName).toSet(),
        );
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).profileEditorNameFirst),
        ),
      );
      return;
    }
    // Concedere PIÙ skip è un indebolimento della protezione, quindi passa
    // dalla sfida di sblocco; toglierne è gratis (vedi [SkipAllowance]). Su un
    // profilo nuovo non c'è niente da indebolire: non esisteva.
    var challengePassed = false;
    if (!widget.isNew &&
        SkipAllowance.isWeakening(_loadedSkipAllowance, _skipAllowance)) {
      final granted = await requireUnlockChallenge(
        context,
        ref,
        action: AppLocalizations.of(context).profileEditorActionRaiseSkips,
      );
      if (!granted) return;
      if (!mounted) return;
      challengePassed = true;
    }
    // Ridurre giorni o fasce di un profilo ACCESO vale quanto spegnerlo per
    // quei minuti: stessa sfida. Su un profilo spento non c'è nulla da
    // allentare, e allargare la copertura è sempre gratis.
    final loadedCoverage = _loadedCoverage;
    // Un salvataggio = al massimo una sfida.
    if (!challengePassed &&
        !widget.isNew &&
        _isEnabled &&
        loadedCoverage != null &&
        ScheduleCoverage.isWeakening(loadedCoverage, _currentCoverage())) {
      final granted = await requireUnlockChallenge(
        context,
        ref,
        action: AppLocalizations.of(context).profileEditorActionLoosenSchedule,
      );
      if (!granted) return;
      if (!mounted) return;
    }

    final repo = ref.read(profileRepositoryProvider);
    final typeCombinations = _timeEnabled
        ? ProfileType.addType(_typeCombinations, ProfileType.time)
        : ProfileType.removeType(_typeCombinations, ProfileType.time);

    int profileId;
    if (widget.isNew) {
      profileId = await repo.createProfile(
        title: title,
        emoji: _emoji,
        dayFlags: _dayFlags,
        blockingMode: _blockingMode,
        typeCombinations: typeCombinations,
        skipAllowance: _skipAllowance,
      );
    } else {
      profileId = widget.profileId!;
      await repo.updateProfileDetails(
        id: profileId,
        title: title,
        emoji: _emoji,
        dayFlags: _dayFlags,
        blockingMode: _blockingMode,
        typeCombinations: typeCombinations,
        skipAllowance: _skipAllowance,
      );
    }

    if (_timeEnabled) {
      await repo.setIntervalsForProfile(profileId, [
        for (final s in _slots)
          (
            from: s.from.hour * 60 + s.from.minute,
            to: s.to.hour * 60 + s.to.minute,
          ),
      ]);
    } else {
      await repo.setIntervalsForProfile(profileId, const []);
    }

    await repo.setWifisForProfile(profileId, _wifiSsids);

    // Persist sezioni per tutti i pacchetti coinvolti (anche quelli
    // svuotati, per garantire coerenza al save del nuovo profilo).
    // Via repository: ogni scrittura notifica il nativo. Prima questo era un
    // insert Drift diretto DOPO l'ultima notifica, e un profilo nuovo che
    // bloccava solo Reels/Shorts non veniva applicato fino a un reload esterno.
    if (widget.isNew) {
      for (final pkg in BlockedSection.supportedPackages) {
        final relevant = _blockedSections
            .where((s) => s.packageName == pkg)
            .toSet();
        if (relevant.isEmpty) continue;
        await repo.setBlockedSections(profileId, pkg, relevant);
      }
    }

    await ref.read(achievementEvaluationProvider.notifier).trigger();
    // Invalidate cache del profilo: ri-aprire l'editor (o una sub-screen che
    // watcha profileByIdProvider) deve vedere i nuovi intervals/wifi/sezioni,
    // non lo snapshot cached in memoria.
    ref.invalidate(profileByIdProvider(profileId));
    if (mounted) context.pop();
  }

  /// Cancellare un profilo ACCESO equivale a spegnerlo, quindi passa dalla
  /// stessa sfida di sblocco dello switch. Su un profilo già spento non c'è
  /// protezione da indebolire: si cancella e basta.
  Future<void> _deleteProfile() async {
    if (_isEnabled) {
      final name = _titleController.text.trim();
      final l10n = AppLocalizations.of(context);
      final granted = await requireUnlockChallenge(
        context,
        ref,
        action: name.isEmpty
            ? l10n.profileEditorActionDeleteGeneric
            : l10n.profileEditorActionDeleteNamed(name),
      );
      if (!granted) return;
    }
    await ref.read(profileRepositoryProvider).deleteProfile(widget.profileId!);
    if (mounted) context.pop();
  }

  void _setAllDay(bool value) {
    setState(() {
      if (value) {
        _slotsBeforeAllDay = _slots;
        _slots = [_allDaySlot];
      } else {
        final saved = _slotsBeforeAllDay;
        // Se le fasce accantonate erano a loro volta un 24h (profilo aperto
        // gia' in "tutto il giorno"), riproporle darebbe un toggle che si
        // spegne senza cambiare nulla di visibile.
        final usable =
            saved != null &&
            !(saved.length == 1 && saved.first.from == saved.first.to);
        _slots = usable ? saved : [_defaultSlot];
        _slotsBeforeAllDay = null;
      }
      _allDay = value;
    });
  }

  Future<void> _pickTime(int slotIndex, bool isStart) async {
    final slot = _slots[slotIndex];
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? slot.from : slot.to,
    );
    if (picked == null) return;
    setState(() {
      _slots[slotIndex] = isStart
          ? slot.copyWith(from: picked)
          : slot.copyWith(to: picked);
    });
  }

  void _addSlot() {
    // Suggerisce una finestra pomeridiana plausibile se non confligge,
    // altrimenti un semplice slot 1h dopo l'ultimo.
    final last = _slots.last;
    final suggestedStart = TimeOfDay(
      hour: (last.to.hour + 1) % 24,
      minute: last.to.minute,
    );
    final suggestedEnd = TimeOfDay(
      hour: (suggestedStart.hour + 2) % 24,
      minute: suggestedStart.minute,
    );
    setState(() {
      _slots = [
        ..._slots,
        _TimeSlotData(from: suggestedStart, to: suggestedEnd),
      ];
    });
  }

  void _removeSlot(int index) {
    if (_slots.length <= 1) return;
    setState(() {
      _slots = [..._slots]..removeAt(index);
    });
  }

  Future<void> _pickEmoji() async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: KoruColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(ctx).profileEditorPickIcon,
                style: const TextStyle(
                  color: KoruColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final e in _emojiPalette)
                    InkWell(
                      onTap: () => Navigator.of(ctx).pop(e),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: KoruColors.primary.withAlpha(40),
                          shape: BoxShape.circle,
                        ),
                        child: Text(e, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) setState(() => _emoji = chosen);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isNew && !_loaded) {
      _loadExisting(widget.profileId!);
    }
    final l10n = AppLocalizations.of(context);

    // Listen reattivo a profilesProvider (StreamProvider, reattivo ai
    // cambi DB via Drift): quando una sub-screen salva (blocked apps,
    // in-app sections, websites) il numero mostrato nelle card qui deve
    // aggiornarsi senza richiedere di uscire/rientrare dall'editor.
    ref.listen(profilesProvider, (prev, next) {
      if (widget.isNew) return;
      final list = next.valueOrNull;
      if (list == null) return;
      final profile = list.where((p) => p.id == widget.profileId).firstOrNull;
      if (profile == null || !mounted) return;
      final newAppsCount = profile.apps.where((a) => a.isEnabled).length;
      final newSections = <BlockedSection>{};
      final newFullyBlocked = <String>{};
      for (final rel in profile.apps) {
        if (rel.isEnabled) newFullyBlocked.add(rel.packageName);
        newSections.addAll(BlockedSection.decodeSet(rel.blockedSectionsJson));
      }
      if (newAppsCount != _appsCount ||
          newSections != _blockedSections ||
          newFullyBlocked != _fullyBlockedPkgs) {
        setState(() {
          _appsCount = newAppsCount;
          _blockedSections = newSections;
          _fullyBlockedPkgs = newFullyBlocked;
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isNew
              ? l10n.profileEditorNewTitle
              : _titleController.text.isEmpty
              ? l10n.profileEditorEditTitle
              : _titleController.text,
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          if (!widget.isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: KoruColors.danger),
              onPressed: _deleteProfile,
            ),
          TextButton(
            onPressed: _save,
            style: TextButton.styleFrom(foregroundColor: KoruColors.primary),
            child: Text(
              l10n.commonSave,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: KoruPullToRefresh(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, kBottomNavClearance),
          children: [
            // ── Identity ────────────────────────────────────────────────
            _IdentityCard(
              emoji: _emoji,
              titleController: _titleController,
              onEmojiTap: _pickEmoji,
              onTitleChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),

            // ── Schedule ────────────────────────────────────────────────
            _Label(l10n.profileEditorSectionSchedule),
            const SizedBox(height: 10),
            _Card(
              child: Column(
                children: [
                  _DayCircles(
                    dayFlags: _dayFlags,
                    onToggle: (day) {
                      setState(
                        () => _dayFlags = DayFlags.toggleDay(_dayFlags, day),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Container(height: 1, color: KoruColors.surfaceElevated),
                  const SizedBox(height: 6),
                  _AllDayRow(value: _allDay, onChanged: _setAllDay),
                  for (var i = 0; i < _slots.length; i++) ...[
                    SizedBox(height: i == 0 ? 14 : 10),
                    Row(
                      children: [
                        Expanded(
                          child: _TimeField(
                            label: l10n.profileEditorStart,
                            time: _slots[i].from,
                            onTap: _allDay ? null : () => _pickTime(i, true),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: KoruColors.textSecondary,
                          ),
                        ),
                        Expanded(
                          child: _TimeField(
                            label: l10n.profileEditorEnd,
                            time: _slots[i].to,
                            onTap: _allDay ? null : () => _pickTime(i, false),
                          ),
                        ),
                        // Lo slot trailing esiste solo quando c'e' qualcosa da
                        // rimuovere: con una sola fascia i due campi occupano
                        // tutta la riga.
                        if (_slots.length > 1)
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: KoruColors.textSecondary,
                            ),
                            onPressed: () => _removeSlot(i),
                            tooltip: l10n.profileEditorRemoveTimeSlot,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                              width: 40,
                              height: 40,
                            ),
                          ),
                      ],
                    ),
                  ],
                  // Con "tutto il giorno" acceso non c'e' nulla da aggiungere:
                  // una seconda fascia sarebbe inglobata dalla 24h.
                  if (!_allDay) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _addSlot,
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.profileEditorAddTimeSlot),
                        style: TextButton.styleFrom(
                          foregroundColor: KoruColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Blocked apps ───────────────────────────────────────────
            _Label(l10n.profileEditorSectionBlockedApps),
            const SizedBox(height: 10),
            _Card(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: KoruColors.dangerContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_appsCount',
                      style: const TextStyle(
                        color: KoruColors.danger,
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
                    onPressed: widget.isNew
                        ? null
                        : () => context.push(
                            '/profiles/${widget.profileId}/apps',
                          ),
                    child: Text(
                      l10n.profileEditorConfigure,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isNew)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                child: Text(
                  l10n.profileEditorSaveFirst,
                  style: const TextStyle(
                    color: KoruColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // ── In-app content ─────────────────────────────────────────
            _Label(l10n.profileEditorSectionInAppContent),
            const SizedBox(height: 10),
            _Card(
              padded: false,
              child: Column(
                children: [
                  for (var i = 0; i < BlockedSection.values.length; i++) ...[
                    () {
                      final s = BlockedSection.values[i];
                      final impliedByFullBlock = _fullyBlockedPkgs.contains(
                        s.packageName,
                      );
                      return _SectionSwitchRow(
                        section: s,
                        value:
                            impliedByFullBlock || _blockedSections.contains(s),
                        impliedByFullBlock: impliedByFullBlock,
                        onChanged: impliedByFullBlock
                            ? null
                            : (v) => _toggleSection(s, v),
                      );
                    }(),
                    if (i < BlockedSection.values.length - 1)
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: Container(
                          height: 1,
                          color: KoruColors.surfaceElevated,
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Websites ───────────────────────────────────────────────
            _Label(l10n.profileEditorSectionWebsites),
            const SizedBox(height: 10),
            _Card(
              child: InkWell(
                onTap: widget.isNew
                    ? null
                    : () => context.push(
                        '/profiles/${widget.profileId}/websites',
                      ),
                child: Row(
                  children: [
                    Icon(
                      Icons.language_outlined,
                      color: widget.isNew
                          ? KoruColors.textSecondary
                          : KoruColors.primary,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        l10n.profileEditorBlockedDomains,
                        style: const TextStyle(
                          color: KoruColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: KoruColors.textSecondary.withAlpha(140),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Skip consentiti ────────────────────────────────────────
            _Label(l10n.profileEditorSectionSkips),
            const SizedBox(height: 10),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SkipAllowanceChips(
                    value: _skipAllowance,
                    onChanged: (v) => setState(() => _skipAllowance = v),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    switch (_skipAllowance) {
                      SkipAllowance.unlimited =>
                        l10n.profileEditorSkipsHintUnlimited,
                      SkipAllowance.none => l10n.profileEditorSkipsHintNone,
                      final n => l10n.profileEditorSkipsHintCount(n),
                    },
                    style: const TextStyle(
                      color: KoruColors.textSecondary,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                  // La nota sulla sessione ha senso solo quando c'è un budget
                  // da esaurire: con "illimitati" o "nessuno" non esiste
                  // nessun contatore che si azzeri.
                  if (_skipAllowance > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.profileEditorSkipsSessionNote,
                      style: TextStyle(
                        color: KoruColors.textSecondary.withAlpha(170),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── WiFi ───────────────────────────────────────────────────
            _Label(l10n.profileEditorSectionOnlyOnWifi),
            const SizedBox(height: 10),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _wifiSsids.isEmpty
                        ? l10n.profileEditorWifiNoFilter
                        : l10n.profileEditorWifiActiveOnlyOn,
                    style: const TextStyle(
                      color: KoruColors.textSecondary,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                  if (_wifiSsids.isNotEmpty) const SizedBox(height: 10),
                  for (final ssid in _wifiSsids)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.wifi,
                            size: 18,
                            color: KoruColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ssid,
                              style: const TextStyle(
                                color: KoruColors.textPrimary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              color: KoruColors.textSecondary,
                            ),
                            onPressed: () => _removeWifi(ssid),
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                  if (_wifiSsids.isNotEmpty) const WifiAccessWarning(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _addCurrentWifi,
                          icon: const Icon(Icons.my_location, size: 18),
                          label: Text(l10n.profileEditorAddCurrentWifi),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: KoruColors.primary,
                            side: const BorderSide(color: KoruColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _addManualWifi,
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(l10n.profileEditorAddWifiByName),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: KoruColors.primary,
                            side: const BorderSide(color: KoruColors.primary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Primitives ─────────────────────────────────────────────────────────────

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
