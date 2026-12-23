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
import '../../providers/app_list_provider.dart';
import '../../providers/permission_status_provider.dart';
import '../../providers/profile_providers.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/koru_pull_to_refresh.dart';
import '../../widgets/unlock_challenge_dialog.dart';

part 'profile_editor_widgets.dart';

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

  /// Modalità salvata. Cambiarla rovescia il senso dell'elenco di app, quindi
  /// al salvataggio l'elenco riparte da vuoto.
  int _loadedBlockingMode = BlockingMode.blocklist;
  bool get _modeChanged =>
      !widget.isNew && _blockingMode != _loadedBlockingMode;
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

  ProfileExtras _extras = ProfileExtras.none;
  ProfileExtras _loadedExtras = ProfileExtras.none;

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
      _extras = profile.extras;
      _loadedExtras = profile.extras;
      _dayFlags = profile.dayFlags;
      _blockingMode = profile.blockingMode;
      _loadedBlockingMode = profile.blockingMode;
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
      challengePassed = true;
    }
    if (!challengePassed && _isEnabled && _modeChanged) {
      final granted = await requireUnlockChallenge(
        context,
        ref,
        action: AppLocalizations.of(context).profileEditorActionChangeMode,
      );
      if (!granted) return;
      if (!mounted) return;
      challengePassed = true;
    }
    if (!challengePassed && _isEnabled && _loadedExtras.isWeakenedBy(_extras)) {
      final granted = await requireUnlockChallenge(
        context,
        ref,
        action: AppLocalizations.of(context).profileEditorActionDropExtras,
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
        extras: _extras,
      );
    } else {
      profileId = widget.profileId!;
      // PRIMA del cambio di modalità: nell'ordine inverso l'elenco dei bloccati
      // varrebbe per un istante come elenco dei permessi.
      if (_modeChanged) await repo.setAppsForProfile(profileId, const []);
      await repo.updateProfileDetails(
        id: profileId,
        title: title,
        emoji: _emoji,
        dayFlags: _dayFlags,
        blockingMode: _blockingMode,
        typeCombinations: typeCombinations,
        skipAllowance: _skipAllowance,
        extras: _extras,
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

  Future<void> _pickAppForOverlay() async {
    final labels = {
      for (final a in ref.read(installedAppsProvider).valueOrNull ?? const [])
        a.packageName: a.label,
    };
    final packages = _fullyBlockedPkgs.toList()
      ..sort((a, b) => (labels[a] ?? a).compareTo(labels[b] ?? b));
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(AppLocalizations.of(ctx).overlayDesignerPickApp),
            ),
            for (final pkg in packages)
              ListTile(
                leading: AppIcon(packageName: pkg),
                title: Text(labels[pkg] ?? pkg),
                onTap: () => Navigator.of(ctx).pop(pkg),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    context.push('/profiles/${widget.profileId}/overlay/$chosen');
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

            // ── App ────────────────────────────────────────────────────
            _Label(l10n.profileEditorSectionApps),
            const SizedBox(height: 10),
            _AppsCard(
              blockingMode: _blockingMode,
              appsCount: _modeChanged ? 0 : _appsCount,
              onModeChanged: (m) => setState(() => _blockingMode = m),
              onConfigure: widget.isNew || _modeChanged
                  ? null
                  : () => context.push('/profiles/${widget.profileId}/apps'),
              // Solo in blocklist: in allowlist le app bloccate non hanno una
              // riga nel profilo su cui salvare l'aspetto.
              onCustomizeOverlay:
                  widget.isNew ||
                      _modeChanged ||
                      _blockingMode == BlockingMode.allowlist ||
                      _fullyBlockedPkgs.isEmpty
                  ? null
                  : _pickAppForOverlay,
            ),
            if (widget.isNew || _modeChanged)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                child: Text(
                  widget.isNew
                      ? l10n.profileEditorSaveFirst
                      : l10n.profileEditorModeChanged,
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
                      final impliedByFullBlock =
                          _blockingMode == BlockingMode.blocklist &&
                          _fullyBlockedPkgs.contains(s.packageName);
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

            // ── Regole a interruttore ──────────────────────────────────
            _Label(l10n.profileEditorSectionExtras),
            const SizedBox(height: 10),
            _ExtrasCard(
              extras: _extras,
              isAllowlist: _blockingMode == BlockingMode.allowlist,
              onChanged: (e) => setState(() => _extras = e),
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
