package com.dev.koru.service

import android.content.Context
import com.dev.koru.db.NativeInterval
import com.dev.koru.db.NativeProfile
import com.dev.koru.overlay.OverlayConfig
import java.util.Calendar

/**
 * Quanti "Apri comunque" concede un profilo, e per quanto valgono.
 *
 * ## Il modello
 * `profiles.skip_allowance` dice quanti skip il profilo regala **per sessione
 * di blocco**; [SkipAllowanceStore] tiene il conto di quelli spesi. Tre valori:
 *
 *  - `-1` illimitati → è il default e il comportamento storico: il countdown
 *    dell'overlay porta al duration picker quante volte si vuole;
 *  - `0` nessuno → l'overlay non mostra affatto il countdown, mostra il
 *    lucchetto. È la stessa forma del cap giornaliero strict, ed è il "blocco
 *    permanente": finché il profilo è attivo non si passa;
 *  - `N > 0` → i primi N blocchi della sessione sono skippabili, dal
 *    successivo l'overlay diventa quello del caso `0` fino alla sessione dopo.
 *
 * L'allowance è **per profilo, non per app**: è un budget condiviso da tutto
 * ciò che quel profilo blocca (app, sezioni in-app, siti). Spenderlo su
 * Instagram lo toglie a YouTube — che è il punto: il tetto misura quante volte
 * cedi, non quante app hai.
 *
 * ## Dove viene IMPOSTO (e non solo contato)
 * L'unico gate che conta è [SkipAllowanceStore.tryConsume], chiamato da
 * [OverlayManager.handleBypassChosen] **prima** di concedere il bypass: legge e
 * incrementa sotto lock cross-process e rifiuta quando il budget è finito.
 * Tutto il resto — il lucchetto al posto del countdown, le durate nascoste nel
 * prompt di estensione — è UX: serve a non offrire ciò che non verrà concesso,
 * ma non è ciò che protegge. La prima versione di questa feature aveva solo
 * l'UX (un flag sulla config dell'overlay) e tre rami su quattro non lo
 * leggevano: il tetto era aggirabile restando dentro l'app e aspettando la
 * scadenza del bypass.
 *
 * ## Che cos'è una "sessione"
 * Un INTERVALLO ASSOLUTO di wall-clock, `[start, end)`, non un'etichetta:
 * [sessionWindow] traduce la finestra di attivazione corrente del profilo in
 * due istanti. Un profilo con fascia 20:00–23:00 concede il suo budget ogni
 * sera; se attraversa la mezzanotte, la sessione è quella iniziata ieri, non
 * due mezze sessioni. Un profilo **senza** vincolo orario (nessuna fascia,
 * fascia 24h, o niente `PROFILE_TYPE_TIME`) non ha un confine naturale: lì la
 * sessione è il giorno, altrimenti il primo esaurirsi del budget sarebbe
 * definitivo per sempre.
 *
 * **Perché istanti e non un'etichetta tipo `w:<data>:<ora-di-inizio>`:**
 * l'etichetta era derivata da dati che l'utente può riscrivere gratis. Spostare
 * l'inizio della fascia da 20:00 a 19:00 è un *rafforzamento* della
 * protezione, quindi non passa (né deve passare) dalla sfida di sblocco — ma
 * cambiava l'etichetta e regalava un budget nuovo, ripetibile ogni 15 secondi.
 * Stesso trucco col toggle "Tutto il giorno", che faceva oscillare la sessione
 * fra la forma giornaliera e quella a finestra. Con gli istanti la regola è
 * un'altra: **una sessione nuova deve COMINCIARE dopo la fine di quella già
 * contata** ([SkipAllowanceStore.startsNewSession]). Riscrivere l'orario per
 * spostarsi *dentro* la sessione in corso non produce nulla.
 *
 * **L'invariante che ne esce, ed è quella da non perdere:** la sessione
 * candidata contiene sempre "adesso" per costruzione, quindi il suo inizio non
 * è mai nel futuro; e una sessione nuova è accettata solo se comincia dopo la
 * fine di quella già contata. Messe insieme: **il budget può ricaricarsi solo
 * quando la sessione precedente è davvero finita nel tempo reale.** Nessuna
 * riscrittura dei dati del profilo può anticiparlo, e nemmeno un cambio di
 * fuso orario — che sposta le date locali ma non sposta "adesso" di un
 * millisecondo. Resta solo l'orologio, ed è il mestiere di [ClockResetGuard].
 *
 * La sessione NON dipende da wifi né da `onUntil`: un profilo legato a un SSID
 * riparte comunque a ogni giorno/finestra. Entrare e uscire dalla rete non
 * ricarica il budget — sarebbe un reset a comando.
 *
 * ## Cosa NON è gateato
 * Solo la direzione che indebolisce. Alzare l'allowance (o passare a
 * illimitati) in UI passa dalla sfida di sblocco; abbassarlo è gratis. Vedi
 * `profile_editor_screen.dart`.
 */
object SkipAllowancePolicy {

    /// Bit `PROFILE_TYPE_TIME` (mirror di [BlockPolicyEvaluator] e del lato Dart).
    private const val PROFILE_TYPE_TIME = 1

    /// Valore di `skip_allowance` che significa "nessun tetto".
    const val UNLIMITED = -1

    private const val DAY_MS = 24L * 3_600_000L
    private const val MINUTES_PER_DAY = 1440

    /**
     * La sessione di blocco corrente del profilo come intervallo assoluto di
     * wall-clock, `[startWall, endWall)`.
     *
     * PURA rispetto al tempo: l'unico "adesso" è quello dentro [cal], che il
     * chiamante passa (il path di blocco ne ha già uno).
     */
    fun sessionWindow(
        profile: NativeProfile,
        intervals: List<NativeInterval>,
        cal: Calendar,
    ): SessionWindow {
        val nowWall = cal.timeInMillis
        val midnight = startOfDay(cal)
        val nowMinutes = ((nowWall - midnight) / 60_000L).toInt()

        val hasTimeType = (profile.typeCombinations and PROFILE_TYPE_TIME) != 0
        // Una fascia 24h (from == to) rende il profilo attivo sempre: non ha un
        // inizio significativo, e mescolarla con altre fasce faceva oscillare la
        // sessione fra "giorno" e "finestra" più volte al giorno. Se ce n'è
        // anche una sola, la sessione È il giorno.
        val hasAllDay = intervals.any { it.fromMinutes == it.toMinutes }
        if (!hasTimeType || intervals.isEmpty() || hasAllDay) {
            return SessionWindow(midnight, midnight + DAY_MS)
        }

        // Fra le fasce che contengono ORA vince quella iniziata PRIMA (la più
        // "vecchia" ancora in corso). Con fasce sovrapposte — es. 23:00→07:00 e
        // 06:00→09:00 — scegliere l'altra spezzerebbe una notte di blocco in
        // due budget alle 06:00. A parità, l'ordine è deterministico.
        val candidates = intervals
            .filter {
                it.fromMinutes != it.toMinutes &&
                    BlockPolicyEvaluator.isNowInInterval(nowMinutes, it.fromMinutes, it.toMinutes)
            }
            .map { iv ->
                val elapsed = minutesSinceStart(nowMinutes, iv.fromMinutes)
                val duration = durationMinutes(iv.fromMinutes, iv.toMinutes)
                Triple(elapsed, iv.fromMinutes, duration)
            }
        val match = candidates.maxWithOrNull(
            compareBy({ it.first }, { it.second }, { it.third }),
        ) ?: return SessionWindow(midnight, midnight + DAY_MS)

        val (elapsedMin, _, durationMin) = match
        val start = nowWall - elapsedMin * 60_000L
        return SessionWindow(start, start + durationMin * 60_000L)
    }

    /// Minuti trascorsi dall'inizio della fascia, con wrap a mezzanotte.
    private fun minutesSinceStart(nowMinutes: Int, fromMinutes: Int): Int =
        ((nowMinutes - fromMinutes) + MINUTES_PER_DAY) % MINUTES_PER_DAY

    /// Durata della fascia in minuti (cross-midnight incluso).
    private fun durationMinutes(fromMinutes: Int, toMinutes: Int): Int =
        ((toMinutes - fromMinutes) + MINUTES_PER_DAY) % MINUTES_PER_DAY

    /// Mezzanotte locale del giorno di [cal]. Copiato dal [Calendar] passato
    /// per non perdere timezone/DST.
    private fun startOfDay(cal: Calendar): Long {
        val c = cal.clone() as Calendar
        c.set(Calendar.HOUR_OF_DAY, 0)
        c.set(Calendar.MINUTE, 0)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        return c.timeInMillis
    }

    /**
     * Stato dell'allowance per il blocco che stiamo per mostrare. `null`
     * quando il profilo non ha tetto (`skipAllowance < 0`): l'overlay si
     * comporta esattamente come prima di questa feature.
     */
    fun stateFor(
        context: Context,
        profile: NativeProfile,
        intervals: List<NativeInterval>,
        cal: Calendar = Calendar.getInstance(),
    ): SkipAllowanceState? {
        if (profile.skipAllowance < 0) return null
        val session = sessionWindow(profile, intervals, cal)
        // Allowance 0: nessuno skip da contare, e soprattutto nessun I/O sul
        // path caldo del blocco.
        if (profile.skipAllowance == 0) {
            return SkipAllowanceState(profile.id, session, allowance = 0, used = 0)
        }
        val used = SkipAllowanceStore.syncSession(context, profile.id, session)
        return SkipAllowanceState(
            profileId = profile.id,
            session = session,
            allowance = profile.skipAllowance,
            // syncSession ritorna -1 se lo store è illeggibile: fail-secure,
            // trattiamo il budget come esaurito. La direzione opposta
            // ("assumo zero spesi") trasformava un file corrotto in skip
            // gratis, che è il contrario di ciò che questo contatore protegge.
            used = if (used < 0) profile.skipAllowance else used,
        )
    }

    /**
     * Innesta il budget del profilo in una (config, policy) costruita
     * altrove — in pratica quella del cap giornaliero
     * ([OverlayPolicies.buildUsageLimitOverlay]).
     *
     * Serve perché le due restrizioni condividono UN SOLO slot di bypass per
     * package: se il cap mostrasse il suo "Open anyway" ignorando il tetto del
     * profilo, quel singolo bypass sospenderebbe anche il blocco di profilo
     * (l'evaluator, allo step 3, accetta qualunque bypass attivo) e il "blocco
     * permanente" avrebbe una porta di servizio. Fondendole, o il cap eredita
     * il lucchetto, o lo skip che concede viene scalato dal budget giusto.
     */
    fun mergeSkipAllowance(
        policy: BypassPolicy,
        config: OverlayConfig,
        state: SkipAllowanceState?,
    ): Pair<OverlayConfig, BypassPolicy> {
        if (state == null) return config to policy
        val merged = policy.copy(skipAllowance = state)
        return if (state.exhausted) {
            config.copy(allowBypassAfterCountdown = false) to merged
        } else {
            config to merged
        }
    }

    /**
     * (config, policy) per un blocco di PROFILO (app / sezione / sito),
     * gemello di [OverlayPolicies.buildUsageLimitOverlay] per i cap.
     *
     * Vive qui e non nei due service perché il path primario
     * ([KoruAccessibilityService]) e il backup ([LockForegroundService]) devono
     * mostrare lo STESSO overlay: se divergono, l'utente vede il blocco
     * indurirsi o ammorbidirsi a seconda che l'AccessibilityService sia vivo,
     * che è esattamente il tipo di deriva che questo codebase paga più caro.
     */
    fun buildProfileBlockOverlay(
        context: Context,
        profile: NativeProfile,
        intervals: List<NativeInterval>,
        baseConfig: OverlayConfig = OverlayConfig.DEFAULT,
        cal: Calendar = Calendar.getInstance(),
    ): Pair<OverlayConfig, BypassPolicy> = mergeSkipAllowance(
        policy = BypassPolicy(),
        config = baseConfig,
        state = stateFor(context, profile, intervals, cal),
    )
}

/**
 * La sessione di blocco come intervallo assoluto `[startWall, endWall)` di
 * wall-clock.
 *
 * Confrontare istanti invece di etichette è ciò che rende il budget immune
 * alle riscritture della fascia oraria: vedi la doc di [SkipAllowancePolicy].
 */
data class SessionWindow(val startWall: Long, val endWall: Long) {
    /// Forma leggibile per i log e per il file dello store.
    override fun toString(): String = "$startWall..$endWall"
}

/**
 * Fotografia dell'allowance di un profilo al momento di un blocco.
 *
 * @property allowance il tetto letto dal DB (0 = nessuno skip; >0 il massimo).
 *   Il caso "illimitati" non arriva mai qui: [SkipAllowancePolicy.stateFor]
 *   ritorna `null`, così il chiamante distingue "nessun tetto" da "tetto
 *   esaurito" senza doverlo dedurre da un numero.
 * @property used skip già spesi nella sessione [session]. È una fotografia:
 *   la decisione VERA la prende [SkipAllowanceStore.tryConsume] sotto lock.
 */
data class SkipAllowanceState(
    val profileId: Int,
    val session: SessionWindow,
    val allowance: Int,
    val used: Int,
) {
    val unlimited: Boolean get() = allowance < 0

    /// Skip ancora disponibili in questa sessione (mai negativo).
    val remaining: Int get() = (allowance - used).coerceAtLeast(0)

    /// Il profilo non concede (più) skip: overlay col lucchetto.
    val exhausted: Boolean get() = !unlimited && remaining <= 0
}
