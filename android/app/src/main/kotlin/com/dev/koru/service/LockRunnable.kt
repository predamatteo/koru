package com.dev.koru.service

import android.content.Context
import android.os.PowerManager
import android.os.SystemClock
import android.util.Log
import com.dev.koru.contract.BlockingContract
import com.dev.koru.db.NativeDatabase
import com.dev.koru.db.NativeAppRelation
import com.dev.koru.db.NativeInterval
import com.dev.koru.db.NativeProfile
import com.dev.koru.overlay.BlockReason
import java.util.Calendar

/**
 * Polling-based blocking engine eseguito da [LockForegroundService] come
 * BACKUP indipendente dall'AccessibilityService.
 *
 * Architettura defense-in-depth: se [KoruAccessibilityService.instance] è
 * vivo, lui fa tutto (event-driven, latenza ~0ms) e questo loop si tira da
 * parte per non duplicare overlay/HOME. Se invece l'accessibility è morta
 * (killata da OEM aggressive battery management, crash, disabilitazione
 * manuale), questo loop continua a far rispettare profili E daily limits
 * con polling 300ms — l'utente vede comunque il blocco.
 *
 * Senza questo backup il blocking è single-point-of-failure: una sola
 * brick run del servizio accessibility = limiti completamente ignorati.
 */
class LockRunnable(
    private val context: Context,
    /// `intervals` sono le fasce del profilo che sta bloccando: servono al
    /// backup per calcolare la sessione di [SkipAllowancePolicy] esattamente
    /// come fa il path primario. Senza, il budget di skip sarebbe applicato
    /// solo quando l'AccessibilityService è vivo.
    private val onBlock: (
        String, String, NativeProfile, NativeAppRelation?, List<NativeInterval>,
    ) -> Unit,
    /// `profile`/`intervals` sono il profilo che blocca lo stesso package (se
    /// esiste) e le sue fasce: servono all'overlay del cap per ereditarne il
    /// budget di skip, esattamente come fa il path primario. Null quando
    /// nessun profilo blocca quel package.
    private val onLimitBlock: (
        pkg: String,
        appLabel: String,
        limitMinutes: Int,
        todayMs: Long,
        profile: NativeProfile?,
        intervals: List<NativeInterval>,
    ) -> Unit,
    private val onUnblock: () -> Unit,
    /// Il path primario (AccessibilityService) è morto o è tornato vivo.
    /// Chiamato solo sulle TRANSIZIONI, dal thread del loop.
    private val onPrimaryEngineChanged: (alive: Boolean) -> Unit = {},
) : Runnable {

    companion object {
        private const val TAG = "LockRunnable"
        private const val POLL_INTERVAL_MS = 300L
        private const val PROFILE_RELOAD_INTERVAL = 100 // ~30s

        /// Al riavvio del processo il service si aggancia qualche secondo dopo:
        /// senza attesa la notifica "blocco spento" lampeggerebbe a ogni avvio.
        private const val ENGINE_OFF_GRACE_MS = 15_000L

        const val MODE_BLOCKLIST = 0
        const val MODE_ALLOWLIST = 1
        const val TYPE_TIME = 1
    }

    @Volatile var isRunning = true
    @Volatile var needsReload = false

    private var profiles = emptyList<NativeProfile>()
    private var profileApps = mutableMapOf<Int, List<NativeAppRelation>>()
    private var profileIntervals = mutableMapOf<Int, List<NativeInterval>>()
    private var profileWifis = mapOf<Int, Set<String>>()
    private var iterationCount = 0
    private var currentlyBlockingPackage: String? = null

    /// Ultimo pkg bypassato che era effettivamente foreground. Mirror del
    /// tracking in KoruAccessibilityService: quando il foreground cambia
    /// verso un'altra app (o launcher), il bypass del pkg precedente viene
    /// revocato. Garantisce che il backup polling abbia lo stesso behavior
    /// del path primario quando l'AccessibilityService è morto.
    /// Granularità: limitata al periodo di poll (300ms/5s/10s).
    /// Anche lo screen-off chiude la sessione: la transizione
    /// interactive→off viene edge-detectata nel loop di run() (checkAndBlock
    /// non gira a schermo spento) e revoca TUTTI i bypass — non solo questo
    /// tracker, che resta null finché accessibility è vivo (early-return
    /// backup-only prima del tracking).
    private var lastBypassedForegroundPkg: String? = null

    /// Stesso insieme del path primario: con una copia locale i launcher aggiunti
    /// là restavano fuori da qui, e il backup poteva valutare la home come app.
    private val skipPackages = KoruAccessibilityService.SKIP_PACKAGES + context.packageName

    override fun run() {
        Log.i(TAG, "=== Blocking loop STARTED ===")
        Thread.sleep(1000) // wait for DB to be ready
        loadProfiles()

        // O12: PowerManager risolto una sola volta. getSystemService non
        // è gratis (lookup ServiceManager) e qui era nel hot loop.
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager

        // Parte true di proposito: se il processo (ri)parte a schermo già
        // spento, la prima iterazione "vede" la transizione e fa catch-up
        // dei bypass orfani di un kill avvenuto durante il doze.
        var wasInteractive = true

        while (isRunning) {
            try {
                trackPrimaryEngine()
                val interactive = pm.isInteractive
                // Screen-off = fine sessione, come l'uscita dall'app. Va
                // edge-detectato qui perché checkAndBlock non gira a schermo
                // spento. revokeAll (non per-pkg): il tracker è null finché
                // accessibility è vivo, ma il bypass nel BypassStore esiste
                // comunque e non deve sopravvivere al lock. Idempotente
                // rispetto alla stessa revoca nel path primario.
                if (!interactive && wasInteractive) {
                    Log.i(TAG, "[BACKUP] Screen off → revoke session bypasses (was tracking $lastBypassedForegroundPkg)")
                    OverlayManager.revokeAllBypasses()
                    lastBypassedForegroundPkg = null
                }
                wasInteractive = interactive
                if (interactive) checkAndBlock()

                iterationCount++
                if (needsReload || iterationCount % PROFILE_RELOAD_INTERVAL == 0) {
                    needsReload = false
                    loadProfiles()
                }

                // Adaptive backoff: il polling 300ms è il backup di emergenza
                // per quando l'AccessibilityService è morto. In quel caso ci
                // serve reattività vera (300ms = max 300ms di lag prima del
                // blocco). Quando invece accessibility è vivo è lui il path
                // primario, e qui basta un check ogni 5s per "siamo ancora
                // qui pronti se cade". Schermo spento: 10s, irrilevante
                // qualunque foreground app perché l'utente non la sta usando.
                val sleepMs = when {
                    !interactive -> 10_000L
                    KoruAccessibilityService.instance != null -> 5_000L
                    else -> POLL_INTERVAL_MS
                }
                Thread.sleep(sleepMs)
            } catch (e: InterruptedException) {
                Log.i(TAG, "Blocking loop interrupted")
                break
            } catch (e: Exception) {
                Log.e(TAG, "Error in blocking loop", e)
                try { Thread.sleep(1000) } catch (_: InterruptedException) { break }
            }
        }
        Log.i(TAG, "=== Blocking loop STOPPED ===")
    }

    private var engineReportedAlive = true
    private var engineDeadSince = 0L

    /// Una lettura @Volatile per giro: nessun costo aggiunto a riposo.
    private fun trackPrimaryEngine() {
        if (KoruAccessibilityService.instance != null) {
            engineDeadSince = 0L
            if (!engineReportedAlive) {
                engineReportedAlive = true
                onPrimaryEngineChanged(true)
            }
            return
        }
        val now = SystemClock.elapsedRealtime()
        if (engineDeadSince == 0L) engineDeadSince = now
        if (engineReportedAlive && now - engineDeadSince >= ENGINE_OFF_GRACE_MS) {
            engineReportedAlive = false
            onPrimaryEngineChanged(false)
        }
    }

    fun reloadProfiles() = loadProfiles()

    private fun loadProfiles() {
        try {
            profiles = NativeDatabase.getEnabledProfiles(context)
            profileApps.clear()
            profileIntervals.clear()
            for (profile in profiles) {
                profileApps[profile.id] = ProfileExtraRules.appRelations(
                    profile,
                    NativeDatabase.getAppRelationsForProfile(context, profile.id),
                ) { ProfileExtraRules.unsupportedBrowsers(context) }
                // Intervals caricati INCONDIZIONATAMENTE (prima solo se il bit
                // TYPE_TIME era attivo): l'evaluator decide lui se gating-are
                // sul tempo (controlla il bit typeCombinations), così la
                // semantica è identica al path accessibility e non c'è un
                // ramo di caricamento divergente da tenere allineato.
                profileIntervals[profile.id] = NativeDatabase.getIntervalsForProfile(context, profile.id)
                Log.i(TAG, "Profile '${profile.title}' (id=${profile.id}): mode=${if (profile.blockingMode == 0) "BLOCKLIST" else "ALLOWLIST"}, apps=${profileApps[profile.id]?.map { it.packageName }}")
            }
            // CR-03: vincolo wifi anche nel backup, via lo stesso store del
            // path accessibility.
            profileWifis = NativeDatabase.getWifiSsidsByProfile(context)
            Log.i(TAG, "Loaded ${profiles.size} active profiles, ${profileWifis.size} with wifi constraints")
        } catch (e: Exception) {
            Log.e(TAG, "Error loading profiles: ${e.message}", e)
            profiles = emptyList()
            profileApps.clear()
            profileIntervals.clear()
            profileWifis = emptyMap()
        }
    }

    private fun checkAndBlock() {
        // PERF/batteria (causa #1 del consumo a riposo sul launcher): GUARDIA
        // SPOSTATA IN CIMA. Quando l'AccessibilityService è vivo lui è il path
        // primario (event-driven, latenza ~0) e questo backup non deve fare
        // NULLA. Prima questa guardia stava DOPO ForegroundDetector.detect():
        // ogni tick (5s a schermo acceso, h24) sparava comunque una query
        // UsageStats cross-process in system_server — e con Koru launcher di
        // default il foreground è SEMPRE un skipPackage (Koru stesso), quindi
        // ~720 query/ora completamente sprecate. Spostata qui: zero lavoro
        // mentre a11y è sano. Subsume anche il fallback 1h di ForegroundDetector
        // (che a riposo scattava a ogni tick).
        //
        // Sicurezza enforcement INVARIATA: il backup (a11y morto, instance==null)
        // prosegue identico col polling 300ms più sotto. Il tracking del bypass
        // che PRIMA precedeva la query è un no-op qui — lastBypassedForegroundPkg
        // resta null finché a11y è vivo (il solo setter è nel ramo Allow,
        // raggiunto solo con instance==null). La revoca dei bypass su screen-off
        // vive in run() (prima di checkAndBlock), non qui, quindi è inalterata.
        // currentlyBlockingPackage=null mantiene lo stato pulito per ripartire
        // netti se a11y cade.
        if (KoruAccessibilityService.instance != null) {
            currentlyBlockingPackage = null
            return
        }

        // NOTE: rimosso il vecchio early-return su `profiles.isEmpty()`:
        // i daily limits sono globali, non profile-scoped, quindi vanno
        // controllati anche se l'utente ha 0 profili abilitati.

        // O12: lookback ridotto a 30s. Default più lungo causava
        // ForegroundDetector a scansionare ~60s di UsageEvents ogni
        // 300ms = uso CPU non necessario. 30s è abbastanza per coprire
        // il caso in cui torniamo dal sleep di un cycle precedente.
        val foreground = ForegroundDetector.detect(context, lookbackMs = 30_000L) ?: run {
            if (iterationCount % 100 == 0) Log.w(TAG, "ForegroundDetector returned null")
            return
        }
        val pkg = foreground.primaryPackage ?: return

        // Auto-revoke del bypass on app exit. Se l'ultimo pkg bypassato
        // tracciato è diverso dal foreground attuale (sia un'altra app,
        // sia skipPackages → launcher), l'utente è uscito → revoca il
        // bypass residuo. Allinea il path backup al primario in
        // KoruAccessibilityService. UsageStats qui è già la fonte
        // authoritative del foreground (ForegroundDetector sopra),
        // quindi non serve doppia verifica.
        val prevBypassed = lastBypassedForegroundPkg
        if (prevBypassed != null && pkg != prevBypassed) {
            OverlayManager.clearBypass(prevBypassed)
            lastBypassedForegroundPkg = null
            Log.i(TAG, "[BACKUP] Bypass auto-revoke: user left $prevBypassed (now $pkg)")
        }

        if (skipPackages.contains(pkg)) {
            if (currentlyBlockingPackage != null) {
                currentlyBlockingPackage = null
                onUnblock()
            }
            return
        }

        // (Guardia BACKUP-ONLY instance!=null spostata in cima a checkAndBlock:
        // se siamo qui, a11y è morto e questo polling è il path attivo.)

        if (iterationCount % 33 == 0) Log.d(TAG, "[BACKUP] Foreground: $pkg")

        // Decisione DELEGATA a [BlockPolicyEvaluator] — STESSA logica del path
        // accessibility (daily limit → bypass profilo → profile loop).
        // Prima il backup aveva una copia divergente: niente wifi (CR-03),
        // intervalli CHIUSI invece di half-open. Ora è l'evaluator a decidere
        // e qui restano solo i side-effect del backup.
        //
        // Letture d'ambiente (lette qui, non dall'AccessibilityService che è
        // morto se siamo arrivati fin qui):
        // - limit (SEC-03 guarded): solo se esiste un cap, evita la query usage.
        // - currentWifiSsid: helper condiviso (CR-03).
        val limitEntry = AppUsageLimitsStore.entryFor(context, pkg)
        val limitMinutes = limitEntry?.minutes ?: 0
        val isLimitStrict = limitEntry?.strict ?: true
        // SEC-03: variante GUARDATA anche nel backup, così il cap resta scattato
        // anche con AccessibilityService morto e data spostata indietro.
        val limitTodayMs = if (limitMinutes > 0) {
            UsageCounter.guardedTodayForegroundMs(context, pkg)
        } else 0L

        // O13: snapshot tramite toList() — loadProfiles() può sostituire
        // l'intera lista da un altro callback (reloadProfiles via Flutter
        // bridge); copiare evita ConcurrentModificationException.
        val cal = Calendar.getInstance()
        // Estratta in una variabile perché serve anche a
        // [BlockPolicyEvaluator.blockingProfileFor] nel ramo del cap.
        val query = BlockQuery(
            packageName = pkg,
            profiles = profiles.toList(),
            profileApps = profileApps.toMap(),
            profileIntervals = profileIntervals.toMap(),
            profileWifis = profileWifis,
            limitMinutes = limitMinutes,
            isLimitStrict = isLimitStrict,
            limitTodayMs = limitTodayMs,
            // Scope per-app (null): il backup non ha node tree, quindi non
            // valuta sezioni/siti → solo bypass per-app, come prima.
            bypassReasonFor = { scope -> OverlayManager.bypassReason(pkg, scope) },
            nowWallMs = System.currentTimeMillis(),
            nowMinutesOfDay = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE),
            todayDayFlag = dayFlag(cal),
            currentWifiSsid = if (profileWifis.isEmpty()) null else currentWifiSsid(context),
            // WEBSITE/SECTION NON sono raggiungibili dal backup: senza
            // AccessibilityService non c'è l'albero dei nodi per rilevare
            // URL o sezioni in-app. È un'asimmetria INTENZIONALE: quando
            // l'accessibility è morto, il blocco siti/sezioni è sospeso.
            // TODO(health-banner): superficiare "blocco website/sezioni in
            // pausa" all'utente quando l'AccessibilityService è giù (UI
            // fuori scope qui).
            websiteScopeDomain = null,
            sectionWireId = null,
            allowlistCanBlock = { AllowlistScope.canBlock(context, it) },
        )
        val decision = BlockPolicyEvaluator.evaluate(query)

        when (decision) {
            is BlockDecision.Block -> when (decision.reason) {
                BlockReason.USAGE_LIMIT -> {
                    if (currentlyBlockingPackage != pkg) {
                        currentlyBlockingPackage = pkg
                        val appLabel = getAppLabel(pkg)
                        Log.w(TAG, ">>> [BACKUP] BLOCKING $pkg (daily limit " +
                            "${decision.todayMs / 60_000}/${limitMinutes}min)")
                        val blockingProfile = BlockPolicyEvaluator.blockingProfileFor(query)
                        onLimitBlock(
                            pkg,
                            appLabel,
                            limitMinutes,
                            decision.todayMs,
                            blockingProfile,
                            blockingProfile?.let { profileIntervals[it.id] } ?: emptyList(),
                        )
                        try {
                            NativeDatabase.insertRestrictedAccessEvent(
                                context,
                                pkg,
                                eventType = 0, // TRIGGERED
                                restrictionType = BlockingContract.RESTRICTION_TYPE_USAGE_LIMIT,
                                timestamp = System.currentTimeMillis(),
                            )
                        } catch (_: Exception) {}
                    }
                    return
                }

                else -> { // APP_BLOCKED (USAGE_LIMIT gestito sopra; WEBSITE/SECTION irraggiungibili)
                    val profile = profiles.firstOrNull { it.id == decision.profileId }
                    if (currentlyBlockingPackage != pkg && profile != null) {
                        currentlyBlockingPackage = pkg
                        val appLabel = getAppLabel(pkg)
                        Log.w(TAG, ">>> [BACKUP] BLOCKING $pkg ($appLabel) by profile '${profile.title}'")
                        onBlock(
                            pkg,
                            appLabel,
                            profile,
                            decision.relation,
                            profileIntervals[profile.id] ?: emptyList(),
                        )
                        try {
                            NativeDatabase.insertRestrictedAccessEvent(
                                context,
                                pkg,
                                eventType = 0, // TRIGGERED
                                restrictionType = BlockingContract.RESTRICTION_TYPE_APP,
                                timestamp = System.currentTimeMillis(),
                            )
                        } catch (_: Exception) {}
                    }
                    return
                }
            }

            is BlockDecision.Allow -> {
                // L'evaluator collassa "bypass attivo" e "nessun blocco" in
                // Allow. Ri-leggiamo isBypassed(pkg) per preservare il tracking
                // del bypass per-app (auto-revoke all'uscita), come prima.
                if (OverlayManager.isBypassed(pkg)) {
                    lastBypassedForegroundPkg = pkg
                }
                if (currentlyBlockingPackage != null) {
                    Log.d(TAG, "<<< [BACKUP] UNBLOCKING (switched to $pkg)")
                    currentlyBlockingPackage = null
                    onUnblock()
                }
                return
            }
        }
    }

    /// Bit del giorno corrente (allineato a [BlockPolicyEvaluator] / DayFlags).
    private fun dayFlag(cal: Calendar): Int = when (cal.get(Calendar.DAY_OF_WEEK)) {
        Calendar.MONDAY -> 1
        Calendar.TUESDAY -> 2
        Calendar.WEDNESDAY -> 4
        Calendar.THURSDAY -> 8
        Calendar.FRIDAY -> 16
        Calendar.SATURDAY -> 32
        Calendar.SUNDAY -> 64
        else -> 0
    }

    private fun getAppLabel(packageName: String): String = try {
        val pm = context.packageManager
        pm.getApplicationLabel(pm.getApplicationInfo(packageName, 0)).toString()
    } catch (_: Exception) {
        packageName
    }
}
