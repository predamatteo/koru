package com.dev.koru.service

import com.dev.koru.db.NativeAppRelation
import com.dev.koru.db.NativeInterval
import com.dev.koru.db.NativeProfile
import com.dev.koru.overlay.BlockReason

/**
 * Motore di DECISIONE puro del blocking engine di Koru.
 *
 * ## Perché esiste (ARCH-01 / CR-01..CR-07)
 * Prima di questo refactor la stessa decisione "questo pkg/sezione/sito va
 * bloccato ORA?" era duplicata a copia-incolla in 4 punti:
 *   - [KoruAccessibilityService.checkAppBlocking]
 *   - [KoruAccessibilityService.checkInAppContentBlocking]
 *   - [KoruAccessibilityService.checkWebsiteBlocking]
 *   - [LockRunnable.checkAndBlock] (backup polling)
 * più il "active now" lato UI in `active_profile_provider.dart`. Le copie
 * divergevano in continuazione (boundary degli intervalli half-open vs chiusi,
 * wifi solo su a11y, focus mancante nel backup, bypass di sezione non scoped):
 * ogni divergenza è un buco di enforcement che l'utente può sfruttare per
 * aggirare i propri limiti.
 *
 * Questo oggetto è l'UNICA fonte di verità della decisione. È **puro**: non
 * fa NESSUNA chiamata Android (niente `Calendar`, `WifiManager`,
 * `System.currentTimeMillis`, niente DB). Tutto l'ambiente — clock, giorno
 * corrente, SSID wifi, e soprattutto lo stato di bypass — viene INIETTATO via
 * [BlockQuery]. Così è testabile con JUnit puro (niente Robolectric) e gli
 * adapter restano i soli responsabili dei side-effect (overlay, HOME, log DB).
 *
 * Gli adapter costruiscono una [BlockQuery], chiamano [evaluate], e fanno il
 * rendering del [BlockDecision] risultante con gli stessi
 * `OverlayManager.show` / `performGoHome` / logging di prima.
 *
 * REGOLA per ogni nuovo decision site: DEVE passare da qui. Non aggiungere
 * un nuovo ramo `if (...)` di blocco in un adapter — estendi [evaluate] e i
 * suoi test (vedi `BlockPolicyParityTest`).
 */

/** Esito della valutazione di una [BlockQuery]. */
sealed interface BlockDecision {
    /** Nessun blocco: l'app/sezione/sito può restare in foreground. */
    object Allow : BlockDecision

    /**
     * Bloccare. L'adapter usa questi campi per scegliere copy/overlay/log,
     * ma NON ricalcola la decisione.
     *
     * @param reason determina copy/icona dell'overlay (riusa [BlockReason]).
     * @param profileId profilo che blocca, o `null` per i blocchi globali
     *   (daily limit) che non sono profile-scoped.
     * @param relation la [NativeAppRelation] sorgente (per overlayConfigJson /
     *   blockedSectionsJson), quando disponibile.
     * @param bypassScopeDomain scope del bypass "Open anyway": per i siti è il
     *   name della regola, per le sezioni è `section:<wireId>`, altrimenti null
     *   (= bypass per-app sull'intero package).
     * @param isStrictLimit / todayMs / limitMs metadati del cap (solo
     *   [BlockReason.USAGE_LIMIT]).
     */
    data class Block(
        val reason: BlockReason,
        val profileId: Int? = null,
        val profileTitle: String,
        val profileEmoji: String? = null,
        val relation: NativeAppRelation? = null,
        val bypassScopeDomain: String? = null,
        val isStrictLimit: Boolean = false,
        val todayMs: Long = 0L,
        val limitMs: Long = 0L,
    ) : BlockDecision
}

/**
 * Tutti gli input della decisione, già letti dall'ambiente dall'adapter.
 *
 * Nota di design: [bypassReasonFor] NON ha default → ometterlo è un errore di
 * compilazione. È intenzionale: il bypass è reason-aware e dual-clock (vedi
 * [OverlayManager.bypassReason] / `BypassStore.isActive`), quindi la sua
 * verifica DEVE restare nello store layer; l'evaluator non deve mai "indovinare"
 * un default che salterebbe il check dual-clock. La lambda chiude su
 * `OverlayManager.bypassReason` con lo scope giusto (null = intero pkg, il name
 * della regola per i siti, `section:<wireId>` per le sezioni).
 *
 * @param limitTodayMs già la variante GUARDATA (SEC-03, anti clock-backward).
 * @param todayDayFlag il singolo bit del giorno corrente (vedi DayFlags lato Dart).
 * @param websiteScopeDomain non-null solo quando l'adapter ha già un match
 *   sito (name della regola, lowercased/trimmed) → l'evaluator applica solo
 *   active-now + bypass guard.
 * @param sectionWireId non-null solo per il check sezioni in-app.
 */
data class BlockQuery(
    val packageName: String,
    val profiles: List<NativeProfile>,
    val profileApps: Map<Int, List<NativeAppRelation>>,
    val profileIntervals: Map<Int, List<NativeInterval>>,
    val profileWifis: Map<Int, Set<String>>,
    val limitMinutes: Int,
    val isLimitStrict: Boolean,
    val limitTodayMs: Long,
    val bypassReasonFor: (scopeDomain: String?) -> BlockReason?,
    val nowWallMs: Long,
    val nowMinutesOfDay: Int,
    val todayDayFlag: Int,
    val currentWifiSsid: String?,
    val websiteScopeDomain: String? = null,
    val sectionWireId: String? = null,
    /** Un'allowlist può bloccare questo package? Vedi [AllowlistScope]. */
    val allowlistCanBlock: (packageName: String) -> Boolean = { true },
)

object BlockPolicyEvaluator {

    /** Bit `PROFILE_TYPE_TIME`, allineato a [KoruAccessibilityService.PROFILE_TYPE_TIME]. */
    private const val PROFILE_TYPE_TIME = 1

    /** `profiles.blocking_mode`: 0 = blocca le app in lista, 1 = blocca le altre. */
    const val MODE_BLOCKLIST = 0
    const val MODE_ALLOWLIST = 1

    /**
     * Un profilo è "attivo ORA"? Reference di correttezza liftata dal path
     * accessibility (era la sua `isProfileActiveNow`, l'unica implementazione
     * corretta), con l'ambiente iniettato.
     *
     * Ordine dei guard (tutti in AND): pausa → onUntil → giorno e
     * finestra temporale → wifi. Manteniamo il check `pausedUntil` anche se la SQL lo
     * pre-filtra (`paused_until >= 0`): serve ai test unitari e fa fail-secure.
     *
     * NON consultiamo `isLocked`/`lockedUntil`: preserva il comportamento
     * corrente (il lockout è un concetto separato dall'enforcement orario).
     */
    fun isProfileActiveNow(
        profile: NativeProfile,
        intervals: List<NativeInterval>,
        wifiSet: Set<String>?,
        nowWallMs: Long,
        nowMinutesOfDay: Int,
        todayDayFlag: Int,
        currentWifiSsid: String?,
    ): Boolean {
        // Pausa: <0 = disabilitato a tempo indeterminato; >0 e nel futuro =
        // in pausa fino a quel wall time.
        if (profile.pausedUntil < 0) return false
        if (profile.pausedUntil > 0 && profile.pausedUntil > nowWallMs) return false
        // onUntil: scadenza assoluta dell'attivazione manuale ("on" fino a X).
        if (profile.onUntil > 0 && nowWallMs > profile.onUntil) return false
        // Giorno + finestra temporale. Con fasce orarie il giorno si valuta
        // PER FASCIA: la coda dopo mezzanotte di una fascia notturna appartiene
        // al giorno in cui la fascia è iniziata (vedi [coversNow]).
        val hasTimeType = (profile.typeCombinations and PROFILE_TYPE_TIME) != 0
        if (hasTimeType && intervals.isNotEmpty()) {
            if (intervals.none {
                    coversNow(
                        profile.dayFlags, todayDayFlag, nowMinutesOfDay,
                        it.fromMinutes, it.toMinutes,
                    )
                }
            ) {
                return false
            }
        } else if (profile.dayFlags and todayDayFlag == 0) {
            return false
        }
        // Wifi: con almeno un SSID vincolato il profilo è inattivo solo quando
        // SAPPIAMO di essere altrove (altra rete, o "" = non connessi). `null`
        // = SSID illeggibile (permesso o servizi di posizione mancanti): il
        // vincolo si ignora e il profilo resta attivo. La direzione opposta
        // spegneva il blocco in silenzio, e bastava revocare un permesso per
        // aggirarlo senza passare dalla sfida.
        if (wifiSet != null && wifiSet.isNotEmpty() &&
            currentWifiSsid != null && currentWifiSsid !in wifiSet
        ) {
            return false
        }
        return true
    }

    /** Il bit del giorno prima di [dayFlag] (lunedì ⇒ domenica). */
    internal fun previousDayFlag(dayFlag: Int): Int = if (dayFlag <= 1) 64 else dayFlag shr 1

    /**
     * La fascia copre ORA, tenendo conto dei giorni scelti? Una fascia che
     * scavalca la mezzanotte (`from > to`) appartiene al giorno in cui INIZIA:
     * "lun–ven 22:00→07:00" copre anche sabato 00:00–07:00 e NON lunedì
     * 00:00–07:00. Mirror di `ScheduleUtils.coversNow` lato Dart.
     */
    internal fun coversNow(
        dayFlags: Int,
        todayDayFlag: Int,
        nowMinutes: Int,
        fromMinutes: Int,
        toMinutes: Int,
    ): Boolean {
        if (!isNowInInterval(nowMinutes, fromMinutes, toMinutes)) return false
        val isTailOfYesterday = fromMinutes > toMinutes && nowMinutes < toMinutes
        val day = if (isTailOfYesterday) previousDayFlag(todayDayFlag) else todayDayFlag
        return dayFlags and day != 0
    }

    /**
     * La decisione di blocco completa. Ordine dei rami CROSS-CHECKATO contro
     * tutte e 3 le funzioni accessibility: nessun guard è stato perso, e in
     * caso di ambiguità si tende verso "blocked" (l'avversario è l'utente che
     * cerca di aggirare i propri limiti).
     *
     * 1. **Daily limit**: cap cumulativo. Valutato PRIMA del bypass di profilo
     *    (un "Open anyway" su un blocco di profilo non ricarica il budget).
     *    STRICT ⇒ ignora QUALSIASI bypass. NON-strict ⇒ sospeso solo da un
     *    bypass NATO dal limite (USAGE_LIMIT / BYPASS_EXPIRED).
     * 2. **Bypass di profilo attivo** (whole-app) ⇒ Allow short-circuit: il cap
     *    è già stato valutato sopra; l'adapter fa il bookkeeping di auto-revoke.
     * 3. **APP match**: per ogni profilo attivo ORA, blocklist contiene /
     *    allowlist (non vuota && non contiene).
     * 4. **SECTION match** (solo se [BlockQuery.sectionWireId] != null): profilo
     *    attivo, relation esiste, app NON bloccata interamente
     *    (`!relation.isEnabled`), blockedSectionsJson contiene il wireId.
     *    CR-07: rispetta il bypass scoped `section:<wireId>`.
     * 5. **WEBSITE match** (solo se [BlockQuery.websiteScopeDomain] != null;
     *    l'adapter ha già fatto girare WebsiteMatcher): rispetta il bypass
     *    per-dominio.
     * 6. else Allow.
     *
     * Il ramo "focus / quick-block", che precedeva il daily limit e vinceva su
     * tutto, è stato rimosso con la tab Focus: nessun adapter produce più uno
     * stato di sessione a tempo.
     */
    fun evaluate(q: BlockQuery): BlockDecision {
        // 1) Daily limit. limitBypassActive = un bypass nato DAL limite stesso.
        val limitBypassActive = q.bypassReasonFor(null).let {
            it == BlockReason.USAGE_LIMIT || it == BlockReason.BYPASS_EXPIRED
        }
        if (q.limitMinutes > 0 && q.limitTodayMs >= q.limitMinutes * 60_000L &&
            (q.isLimitStrict || !limitBypassActive)
        ) {
            return BlockDecision.Block(
                reason = BlockReason.USAGE_LIMIT,
                profileTitle = if (q.isLimitStrict) "Daily limit · strict" else "Daily limit",
                profileEmoji = "⏳", // ⏳
                isStrictLimit = q.isLimitStrict,
                todayMs = q.limitTodayMs,
                limitMs = q.limitMinutes * 60_000L,
            )
        }

        // 3) Bypass di profilo (whole-app) attivo ⇒ Allow. Il cap è già stato
        // valutato sopra e non scavalcato; qui sopprimiamo il re-block per la
        // durata scelta (l'adapter traccia il pkg per l'auto-revoke).
        if (q.bypassReasonFor(null) != null) return BlockDecision.Allow

        // 4) APP match. Fra i profili attivi che bloccano questo package vince
        // il PIÙ SEVERO in termini di skip concessi (vedi [skipRank]), non il
        // primo in ordine di creazione: è quel profilo che decide se e quante
        // volte si può passare, quindi dev'essere anche quello che intesta il
        // blocco e da cui si scala il budget.
        //
        // Senza questa regola bastava aggiungere l'app a un profilo più
        // vecchio e più permissivo — operazione che NON passa dalla sfida di
        // sblocco, perché aggiungere app a una blocklist rafforza — per
        // sostituire un "blocco permanente" con un overlay a skip illimitati.
        val blocking = blockingProfileFor(q)
        if (blocking != null) {
            val apps = q.profileApps[blocking.id] ?: emptyList()
            return BlockDecision.Block(
                reason = BlockReason.APP_BLOCKED,
                profileId = blocking.id,
                profileTitle = blocking.title,
                profileEmoji = blocking.emoji,
                relation = apps.firstOrNull { it.packageName == q.packageName },
            )
        }

        // 5) SECTION match (in-app content). Solo se l'adapter ha rilevato una
        // sezione (sectionWireId != null).
        val sectionWireId = q.sectionWireId
        if (sectionWireId != null) {
            for (profile in q.profiles) {
                if (!isActive(q, profile)) continue
                val apps = q.profileApps[profile.id] ?: continue
                val relation = apps.firstOrNull { it.packageName == q.packageName } ?: continue
                // App bloccata interamente ⇒ la gestisce il path APP, non qui.
                // In allowlist "enabled" vuol dire PERMESSA: le sue sezioni si
                // valutano eccome ("solo Instagram, ma senza Reels").
                if (relation.isEnabled && profile.blockingMode == MODE_BLOCKLIST) continue
                val json = relation.blockedSectionsJson ?: continue
                if (!json.contains(sectionWireId)) continue
                // CR-07: bypass scoped alla sezione. Senza questo guard un
                // "Open anyway" sulla sezione non aveva effetto (il bypass era
                // keyed a section:<wireId> ma il check non lo leggeva).
                val scope = "section:$sectionWireId"
                if (q.bypassReasonFor(scope) != null) return BlockDecision.Allow
                return BlockDecision.Block(
                    reason = BlockReason.SECTION_BLOCKED,
                    profileId = profile.id,
                    profileTitle = profile.title,
                    profileEmoji = profile.emoji,
                    relation = relation,
                    bypassScopeDomain = scope,
                )
            }
        }

        // 6) WEBSITE match. L'adapter ha già fatto girare BrowserUrlDetector +
        // WebsiteMatcher.firstMatch e passa il name della regola matchata
        // (lowercased/trimmed) come websiteScopeDomain, con `profiles`
        // ristretto al solo profilo che ha fatto match.
        val websiteScope = q.websiteScopeDomain
        if (websiteScope != null) {
            for (profile in q.profiles) {
                if (!isActive(q, profile)) continue
                // Bypass per-dominio: "Open anyway" su QUESTO sito sblocca solo
                // questo dominio, gli altri restano bloccati.
                if (q.bypassReasonFor(websiteScope) != null) return BlockDecision.Allow
                return BlockDecision.Block(
                    reason = BlockReason.WEBSITE_BLOCKED,
                    profileId = profile.id,
                    profileTitle = profile.title,
                    profileEmoji = profile.emoji,
                    bypassScopeDomain = websiteScope,
                )
            }
        }

        return BlockDecision.Allow
    }

    /**
     * Il profilo attivo che blocca [BlockQuery.packageName] a livello di APP,
     * scegliendo il più severo per skip concessi. `null` se nessuno lo blocca.
     *
     * Pubblica perché serve anche FUORI dalla decisione: l'overlay del cap
     * giornaliero deve ereditare il budget di skip del profilo che blocca la
     * stessa app (le due restrizioni condividono un solo slot di bypass, quindi
     * un "Open anyway" concesso dal cap sospenderebbe anche il blocco di
     * profilo). Ricavarlo qui invece che riscrivere il match blocklist/
     * allowlist nell'adapter è la solita regola: la conoscenza di "chi blocca
     * cosa" sta in un posto solo.
     */
    fun blockingProfileFor(q: BlockQuery): NativeProfile? = q.profiles
        .filter { isActive(q, it) && blocksApp(q, it) }
        .minByOrNull { skipRank(it.skipAllowance) }

    /**
     * Il profilo blocca [BlockQuery.packageName] a livello di APP? Estratto dal
     * loop dello step 4 perché ora serve due volte (filtro + scelta del più
     * severo) e perché la semantica blocklist/allowlist non va riscritta due
     * volte.
     */
    private fun blocksApp(q: BlockQuery, profile: NativeProfile): Boolean =
        targetsApp(profile, q.profileApps[profile.id].orEmpty(), q.packageName, q.allowlistCanBlock)

    /**
     * [packageName] è fra le app che [profile] blocca QUANDO è attivo? Non dice
     * se lo è ora: serve anche a chi pianifica il prossimo confine orario.
     */
    fun targetsApp(
        profile: NativeProfile,
        apps: List<NativeAppRelation>,
        packageName: String,
        allowlistCanBlock: (String) -> Boolean,
    ): Boolean {
        val listed = apps.any { it.isEnabled && it.packageName == packageName }
        return when (profile.blockingMode) {
            MODE_BLOCKLIST -> listed
            // Lista vuota ⇒ non blocca nulla: un profilo appena creato non deve
            // chiudere l'intero telefono.
            MODE_ALLOWLIST ->
                !listed && apps.any { it.isEnabled } && allowlistCanBlock(packageName)
            else -> false
        }
    }

    /**
     * Ordine di SEVERITÀ di `skip_allowance`: 0 (nessuno skip) è il più severo,
     * `-1` (illimitati) il più permissivo. Mirror di `SkipAllowance._rank` lato
     * Dart — il -1 va normalizzato, altrimenti un confronto numerico leggerebbe
     * "illimitati" come il valore più restrittivo di tutti.
     */
    private fun skipRank(skipAllowance: Int): Int =
        if (skipAllowance < 0) Int.MAX_VALUE else skipAllowance

    /** Overload interno: applica [isProfileActiveNow] usando l'env di [q]. */
    private fun isActive(q: BlockQuery, profile: NativeProfile): Boolean =
        isProfileActiveNow(
            profile = profile,
            intervals = q.profileIntervals[profile.id] ?: emptyList(),
            wifiSet = q.profileWifis[profile.id],
            nowWallMs = q.nowWallMs,
            nowMinutesOfDay = q.nowMinutesOfDay,
            todayDayFlag = q.todayDayFlag,
            currentWifiSsid = q.currentWifiSsid,
        )

    /**
     * Il minuto-del-giorno corrente cade nell'intervallo [fromMinutes, ...)?
     * Semantica CANONICA (allineata a `ScheduleUtils.isNowInRange` lato Dart):
     *   - `from == to` ⇒ 24h (sempre dentro);
     *   - `from <  to` ⇒ half-open `[from, to)` (to escluso);
     *   - `from >  to` ⇒ cross-midnight (es. 22:00→06:00): dentro se
     *     `now >= from || now < to`.
     */
    internal fun isNowInInterval(nowMinutes: Int, fromMinutes: Int, toMinutes: Int): Boolean =
        when {
            fromMinutes == toMinutes -> true
            fromMinutes < toMinutes -> nowMinutes in fromMinutes until toMinutes
            else -> nowMinutes >= fromMinutes || nowMinutes < toMinutes
        }

    /**
     * Minuti (1..1440) dal minuto-del-giorno [nowMinutes] al PROSSIMO confine
     * (inizio O fine) tra gli [intervals], con wrap a mezzanotte. `null` se non
     * esiste alcun confine significativo (lista vuota, o solo intervalli 24h
     * `from == to`).
     *
     * Serve a schedulare un re-check del blocco quando un confine orario viene
     * attraversato MENTRE l'app è già in foreground: a quel confine non arriva
     * alcun `TYPE_WINDOW_STATE_CHANGED`, quindi
     * [KoruAccessibilityService.checkAppBlocking] non verrebbe mai richiamato
     * spontaneamente (stesso blind-spot già coperto per bypass-TTL e
     * daily-limit). Un confine che cade ESATTAMENTE ORA è mappato a 1440
     * (= fra 24h), non a 0: "ora" la decisione è già stata presa da questo
     * stesso check, il prossimo utile è il giro successivo.
     */
    internal fun minutesUntilNextBoundary(nowMinutes: Int, intervals: List<NativeInterval>): Int? {
        var best: Int? = null
        for (iv in intervals) {
            if (iv.fromMinutes == iv.toMinutes) continue // 24h: nessun confine
            for (boundary in intArrayOf(iv.fromMinutes, iv.toMinutes)) {
                val delta = ((boundary - nowMinutes) % 1440 + 1440) % 1440 // 0..1439
                val d = if (delta == 0) 1440 else delta
                if (best == null || d < best) best = d
            }
        }
        return best
    }
}
