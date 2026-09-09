package com.dev.koru.service

import android.content.Context
import android.os.SystemClock
import android.util.Log
import com.dev.koru.diagnostics.BlackBox
import org.json.JSONObject

/**
 * Quanti skip ("Apri comunque") un profilo ha già speso nella SESSIONE di
 * blocco corrente, e — soprattutto — il punto in cui si dice di no.
 *
 * Il tetto vive in `profiles.skip_allowance` (Drift lo possiede, il nativo lo
 * legge); il CONSUMO vive qui, su file, e non in Drift di proposito: viene
 * scritto dal path di enforcement — lo stesso che deve restare vivo quando
 * l'app Flutter non gira affatto — e letto sul percorso caldo di ogni blocco.
 *
 * File: `filesDir/koru_skip_counts.json`.
 * Schema:
 * ```
 * { "42": {"start": 1789..., "end": 1789..., "count": 2,
 *          "wall_ms": 1789..., "elapsed_ms": 987...} }
 * ```
 * La chiave è l'id del profilo; `start`/`end` sono la sessione di blocco come
 * intervallo assoluto di wall-clock (vedi [SkipAllowancePolicy.sessionWindow]).
 *
 * ## Le due regole che contano
 *
 * 1. **[tryConsume] è l'unico gate.** Legge, decide e incrementa dentro lo
 *    stesso lock cross-process, e rifiuta quando il budget è finito. Tutto ciò
 *    che sta a monte (il lucchetto al posto del countdown) è UX: utile, ma se
 *    fosse l'unica difesa basterebbe un ramo di interfaccia che non la legge —
 *    ed è esattamente com'era la prima versione. Questo chiude anche il TOCTOU
 *    fra il path a11y e il backup polling, che potevano fotografare entrambi
 *    `used = 0` e concedere due skip su un tetto di uno.
 *
 * 2. **Una sessione nuova deve cominciare DOPO la fine di quella già
 *    contata** ([startsNewSession]), e il tempo trascorso dev'essere credibile
 *    ([ClockResetGuard]). La prima condizione difende dai dati — riscrivere la
 *    fascia oraria del profilo sposta la finestra, ma non la sposta *avanti*
 *    rispetto alla sessione in corso, quindi non regala nulla. La seconda
 *    difende dall'orologio.
 *
 * Direzione delle ambiguità: **fail-secure**. File illeggibile, scrittura
 * fallita, dubbi sul tempo trascorso ⇒ si tiene il conteggio (o lo si assume
 * pieno) e lo skip non viene concesso. È l'opposto di [BypassCountStore], dove
 * un fallimento costa qualche secondo di countdown: qui costerebbe la via
 * d'uscita da un blocco che l'utente ha chiesto di rendere invalicabile.
 */
object SkipAllowanceStore {
    private const val TAG = "SkipAllowanceStore"
    private const val FILE_NAME = "koru_skip_counts.json"

    /// Ogni quanto rinfrescare la baseline temporale mentre un cambio di
    /// sessione resta NEGATO. Senza questo refresh la baseline diventa un
    /// fossile: dopo un reboot avvenuto più di 48h dopo l'ultimo skip, ogni
    /// confronto successivo ricadrebbe per sempre nello stesso ramo negativo e
    /// il profilo non concederebbe più uno skip nemmeno mesi dopo. Rinfrescarla
    /// non regala nulla: un reset avviene solo al cambio di sessione, e ogni
    /// cambio viene comunque ri-valutato contro la baseline aggiornata.
    private const val DENIED_REFRESH_INTERVAL_MS = 60_000L

    /// Consumo di un profilo dentro UNA sessione, con la baseline temporale
    /// che serve a [ClockResetGuard].
    internal data class Entry(
        val sessionStart: Long,
        val sessionEnd: Long,
        val count: Int,
        val wallMs: Long,
        val elapsedMs: Long,
    )

    internal data class State(val entries: Map<Int, Entry>) {
        companion object {
            val EMPTY = State(emptyMap())
        }
    }

    private val store = FileBackedStore(
        fileName = FILE_NAME,
        codec = object : FileBackedStore.Codec<State> {
            override fun serialize(value: State): String {
                val json = JSONObject()
                for ((profileId, e) in value.entries) {
                    json.put(
                        profileId.toString(),
                        JSONObject().apply {
                            put("start", e.sessionStart)
                            put("end", e.sessionEnd)
                            put("count", e.count)
                            put("wall_ms", e.wallMs)
                            put("elapsed_ms", e.elapsedMs)
                        },
                    )
                }
                return json.toString()
            }

            override fun deserialize(raw: String): State {
                val json = JSONObject(raw)
                val entries = mutableMapOf<Int, Entry>()
                val keys = json.keys()
                while (keys.hasNext()) {
                    val k = keys.next()
                    val id = k.toIntOrNull() ?: continue
                    val obj = json.optJSONObject(k) ?: continue
                    entries[id] = Entry(
                        sessionStart = obj.optLong("start", 0L),
                        sessionEnd = obj.optLong("end", 0L),
                        count = obj.optInt("count", 0),
                        wallMs = obj.optLong("wall_ms", 0L),
                        elapsedMs = obj.optLong("elapsed_ms", 0L),
                    )
                }
                return State(entries.toMap())
            }
        },
        // SEC-09 — fail-secure: su file corrotto si tengono gli ULTIMI
        // conteggi noti di questo processo invece di ripartire da zero.
        // "Zero spesi" avrebbe significato che troncare il file (o una
        // scrittura interrotta a metà) restituisce il budget pieno, cioè
        // proprio la via d'uscita che il tetto deve togliere.
        corruptFallback = { lastCached -> lastCached ?: State.EMPTY },
    )

    /**
     * Allinea l'entry del profilo alla sessione [session] e ritorna gli skip
     * già spesi in essa. `-1` se lo store non è leggibile/scrivibile — il
     * chiamante deve trattarlo come budget esaurito (vedi
     * [SkipAllowancePolicy.stateFor]).
     *
     * Scrive SOLO quando la sessione cambia (una volta per finestra), oppure
     * ogni [DENIED_REFRESH_INTERVAL_MS] mentre un cambio resta negato: dentro
     * la stessa sessione il path caldo del blocco resta in sola lettura.
     */
    fun syncSession(context: Context, profileId: Int, session: SessionWindow): Int {
        return try {
            val entry = store.read(context).entries[profileId]
            val nowWall = System.currentTimeMillis()
            val nowElapsed = SystemClock.elapsedRealtime()
            // Ancora dentro la sessione già contata: niente da materializzare.
            if (entry != null && !isSessionChange(entry, session)) return entry.count

            var used = 0
            val ok = store.mutate(context) { state ->
                // Ri-letta FRESCA sotto lock: un altro processo può aver
                // materializzato la stessa sessione nel frattempo.
                val current = state.entries[profileId]
                val fresh = startsNewSession(current, session, nowWall, nowElapsed)
                used = if (fresh) 0 else current?.count ?: 0
                when {
                    fresh -> State(
                        state.entries + (
                            profileId to Entry(
                                sessionStart = session.startWall,
                                sessionEnd = session.endWall,
                                count = 0,
                                wallMs = nowWall,
                                elapsedMs = nowElapsed,
                            )
                            ),
                    )
                    // Cambio negato: si resta aggrappati alla sessione vecchia
                    // (col suo conteggio), ma si rinfresca la baseline così il
                    // blocco dura al massimo fino al prossimo confine e non per
                    // sempre.
                    current != null &&
                        nowWall - current.wallMs > DENIED_REFRESH_INTERVAL_MS ->
                        State(
                            state.entries + (
                                profileId to current.copy(
                                    wallMs = nowWall,
                                    elapsedMs = nowElapsed,
                                )
                                ),
                        )
                    else -> state
                }
            }
            if (!ok) {
                logFailure("syncSession: scrittura fallita per il profilo $profileId")
                return -1
            }
            used
        } catch (e: Exception) {
            logFailure("syncSession: lettura fallita per il profilo $profileId (${e.message})")
            -1
        }
    }

    /**
     * **Il gate.** Prova a spendere uno skip del profilo nella sessione data:
     * ritorna `true` solo se il budget lo consentiva E l'incremento è stato
     * scritto. Lettura, decisione e scrittura avvengono dentro lo stesso lock
     * cross-process, quindi due path che valutano lo stesso blocco in
     * parallelo non possono concedere due skip su un tetto di uno.
     *
     * @param allowance il tetto corrente del profilo (`< 0` = illimitato:
     *   ritorna `true` senza toccare il file).
     */
    fun tryConsume(
        context: Context,
        profileId: Int,
        session: SessionWindow,
        allowance: Int,
    ): Boolean {
        if (allowance < 0) return true
        if (allowance == 0) return false
        return try {
            val nowWall = System.currentTimeMillis()
            val nowElapsed = SystemClock.elapsedRealtime()
            var granted = false
            val ok = store.mutate(context) { state ->
                val current = state.entries[profileId]
                val fresh = startsNewSession(current, session, nowWall, nowElapsed)
                val used = if (fresh) 0 else current?.count ?: 0
                if (used >= allowance) {
                    granted = false
                    return@mutate state
                }
                granted = true
                State(
                    state.entries + (
                        profileId to Entry(
                            // Sessione contestata (cambio negato): l'incremento
                            // va sul conteggio VECCHIO, altrimenti concedere uno
                            // skip legittimerebbe la sessione che il guard ha
                            // appena rifiutato.
                            sessionStart = if (fresh) session.startWall else current!!.sessionStart,
                            sessionEnd = if (fresh) session.endWall else current!!.sessionEnd,
                            count = used + 1,
                            wallMs = nowWall,
                            elapsedMs = nowElapsed,
                        )
                        ),
                )
            }
            if (!ok) {
                // Scrittura fallita: NON concediamo. Uno skip non contabilizzato
                // è un tetto che non esiste (CR-09: gli store di enforcement
                // devono propagare il fallimento, non ingoiarlo).
                logFailure("tryConsume: scrittura fallita per il profilo $profileId")
                return false
            }
            granted
        } catch (e: Exception) {
            logFailure("tryConsume: fallita per il profilo $profileId (${e.message})")
            false
        }
    }

    /**
     * Azzera il contatore di un profilo. Non serve alla cancellazione di un
     * profilo — Drift dichiara `id` come AUTOINCREMENT, quindi SQLite non
     * ricicla gli id e un entry orfano non può essere ereditato da nessuno —
     * ma è il punto d'ingresso per un reset esplicito (debug, o un'azione
     * "restituisci gli skip" se un giorno la vorremo in UI).
     */
    fun clear(context: Context, profileId: Int) {
        try {
            store.mutate(context) { state ->
                if (!state.entries.containsKey(profileId)) state
                else State(state.entries - profileId)
            }
        } catch (e: Exception) {
            Log.w(TAG, "Reset del contatore skip fallito", e)
        }
    }

    /**
     * [session] apre davvero una sessione nuova rispetto a [entry]?
     *
     * Due condizioni, entrambe necessarie:
     *  1. la sessione candidata deve COMINCIARE dopo la fine di quella già
     *     contata. Riscrivere la fascia oraria del profilo (anticiparne
     *     l'inizio, accendere/spegnere "tutto il giorno") sposta la finestra
     *     ma la lascia sovrapposta a quella in corso: nessun budget nuovo.
     *     È ciò che rende il tetto indipendente da dati che l'utente può
     *     riscrivere gratis — quelle modifiche RAFFORZANO la protezione,
     *     quindi non passano (né devono passare) dalla sfida di sblocco.
     *  2. il tempo trascorso dev'essere credibile ([ClockResetGuard]):
     *     spostare la data in avanti crea una finestra "successiva" senza che
     *     sia passato un minuto.
     */
    internal fun startsNewSession(
        entry: Entry?,
        session: SessionWindow,
        nowWall: Long,
        nowElapsed: Long,
    ): Boolean {
        if (entry == null) return true
        if (!isSessionChange(entry, session)) return false
        // Nessuna baseline (entry scritto da una versione precedente o file
        // ripristinato): non c'è nulla da verificare, il cambio vale.
        if (entry.wallMs <= 0L || entry.elapsedMs <= 0L) return true
        return ClockResetGuard.allowsReset(entry.wallMs, entry.elapsedMs, nowWall, nowElapsed)
    }

    /// La sessione candidata è successiva a quella registrata? `false` significa
    /// "stessa sessione" — inclusa la finestra riscritta che si sovrappone.
    private fun isSessionChange(entry: Entry, session: SessionWindow): Boolean =
        session.startWall >= entry.sessionEnd

    private fun logFailure(message: String) {
        Log.e(TAG, message)
        // Un tetto che smette di contare in silenzio è indistinguibile da un
        // tetto che funziona finché non serve: lasciamo una traccia nel log
        // persistente, che è dove si guarda quando l'enforcement "sembra" ok.
        BlackBox.log("SKIP", message)
    }

    // ---------------- test hooks ----------------

    internal fun invalidateCacheForTest() = store.invalidateCacheForTest()

    /// Serve a piazzare una baseline temporale ARBITRARIA (es. "l'ultimo skip
    /// è di cinque giorni fa, prima di un reboot") senza poter spostare
    /// l'orologio della JVM di test.
    internal fun writeEntryForTest(context: Context, profileId: Int, entry: Entry) {
        store.mutate(context) { state -> State(state.entries + (profileId to entry)) }
    }

    internal fun entryForTest(context: Context, profileId: Int): Entry? =
        store.read(context).entries[profileId]
}
