package com.dev.koru.service

import android.content.Context
import android.os.SystemClock
import android.util.Log
import org.json.JSONObject

/**
 * Quanti skip ("Apri comunque") un profilo ha già speso nella SESSIONE di
 * blocco corrente.
 *
 * Il tetto vive in `profiles.skip_allowance` (Drift lo possiede, il nativo lo
 * legge); il CONSUMO vive qui, su file, e non in Drift di proposito: viene
 * scritto dal path di enforcement — lo stesso che deve restare vivo quando
 * l'app Flutter non gira affatto — e letto sul percorso caldo di ogni blocco.
 *
 * File: `filesDir/koru_skip_counts.json`.
 * Schema:
 * ```
 * { "42": {"token": "w:2026-09-06:1320", "count": 2,
 *          "wall_ms": 1789..., "elapsed_ms": 987...} }
 * ```
 * La chiave è l'id del profilo; `token` identifica la sessione (vedi
 * [SkipAllowancePolicy.sessionToken]). Cambio di token ⇒ nuova sessione ⇒
 * contatore a zero, ma **solo se il tempo trascorso è credibile**
 * ([ClockResetGuard]): altrimenti spostare la data in avanti di un giorno
 * senza uscire dalla finestra oraria regalerebbe un giro di skip freschi.
 * Direzione dell'ambiguità: si tiene il conteggio vecchio ⇒ più frizione.
 *
 * Perdite tollerate: come ogni [FileBackedStore] write-behind, un kill del
 * processo fra il tap e il flush può perdere un incremento. Il costo è uno
 * skip in più concesso, non un blocco saltato.
 */
object SkipAllowanceStore {
    private const val TAG = "SkipAllowanceStore"
    private const val FILE_NAME = "koru_skip_counts.json"

    /// Consumo di un profilo dentro UNA sessione, con la baseline temporale
    /// che serve a [ClockResetGuard] per decidere se il prossimo token nuovo
    /// è un vero cambio di sessione o un orologio spostato.
    internal data class Entry(
        val token: String,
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
                            put("token", e.token)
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
                        token = obj.optString("token", ""),
                        count = obj.optInt("count", 0),
                        wallMs = obj.optLong("wall_ms", 0L),
                        elapsedMs = obj.optLong("elapsed_ms", 0L),
                    )
                }
                return State(entries.toMap())
            }
        },
        // File corrotto ⇒ stato vuoto ⇒ zero skip consumati ⇒ l'utente riparte
        // con l'allowance piena. NON è la direzione più dura, ma è la stessa
        // che [BypassCountStore] adotta per la frizione progressiva, e questo
        // contatore non è un hard cap: `skipAllowance = 0` (blocco permanente)
        // non passa nemmeno da qui, lo decide la colonna del profilo.
        corruptFallback = { State.EMPTY },
    )

    /**
     * Skip già spesi dal profilo nella sessione [token]. Read-only: un
     * rollover di sessione si materializza al prossimo [consume].
     */
    fun usedFor(context: Context, profileId: Int, token: String): Int = try {
        val entry = store.read(context).entries[profileId]
        resolveUsed(entry, token, System.currentTimeMillis(), SystemClock.elapsedRealtime())
    } catch (e: Exception) {
        Log.w(TAG, "Lettura del contatore skip fallita, assumo 0", e)
        0
    }

    /**
     * Registra uno skip appena concesso e ritorna il nuovo totale della
     * sessione. RMW atomico sotto lock cross-process.
     */
    fun consume(context: Context, profileId: Int, token: String): Int {
        var result = 0
        try {
            val nowWall = System.currentTimeMillis()
            val nowElapsed = SystemClock.elapsedRealtime()
            store.mutate(context) { state ->
                val entry = state.entries[profileId]
                val fresh = startsNewSession(entry, token, nowWall, nowElapsed)
                result = (if (fresh) 0 else entry?.count ?: 0) + 1
                // Il token scritto è quello ATTUALE solo se il cambio di
                // sessione è stato creduto; se il guard l'ha negato restiamo
                // aggrappati alla sessione vecchia, altrimenti il primo skip
                // "riscriverebbe" la sessione contestata e da lì in poi il
                // token contestato risulterebbe quello corrente.
                State(
                    state.entries + (
                        profileId to Entry(
                            token = if (fresh || entry == null) token else entry.token,
                            count = result,
                            // Baseline sempre fresca: senza, un orologio
                            // spostato una volta congelerebbe il contatore per
                            // sempre (ogni confronto successivo resterebbe
                            // incoerente) e il profilo non concederebbe più
                            // uno skip nemmeno mesi dopo.
                            wallMs = nowWall,
                            elapsedMs = nowElapsed,
                        )
                        ),
                )
            }
        } catch (e: Exception) {
            Log.e(TAG, "Incremento del contatore skip fallito", e)
            return 0
        }
        return result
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
     * Decisione PURA: quanti skip valgono come "già spesi" per [token], dato
     * l'entry salvato. Stesso token ⇒ il conteggio salvato. Token diverso ⇒
     * sessione nuova, quindi 0, **ma solo se** [ClockResetGuard] crede al
     * tempo trascorso; se no si tiene il conteggio vecchio (fail-secure).
     */
    internal fun resolveUsed(
        entry: Entry?,
        token: String,
        nowWall: Long,
        nowElapsed: Long,
    ): Int {
        if (entry == null) return 0
        return if (startsNewSession(entry, token, nowWall, nowElapsed)) 0 else entry.count
    }

    /**
     * [token] apre davvero una sessione nuova rispetto a [entry]? Stesso token
     * ⇒ no. Token diverso ⇒ sì, **ma solo se** [ClockResetGuard] crede al tempo
     * trascorso: senza questo guard, spostare la data in avanti di un giorno
     * restando dentro la stessa fascia oraria cambierebbe il token e
     * regalerebbe un giro di skip freschi.
     */
    internal fun startsNewSession(
        entry: Entry?,
        token: String,
        nowWall: Long,
        nowElapsed: Long,
    ): Boolean {
        if (entry == null) return true
        if (entry.token == token) return false
        // Nessuna baseline (entry scritto da una versione precedente o file
        // ripristinato): non c'è nulla da verificare, il cambio di sessione
        // vale.
        if (entry.wallMs <= 0L || entry.elapsedMs <= 0L) return true
        return ClockResetGuard.allowsReset(entry.wallMs, entry.elapsedMs, nowWall, nowElapsed)
    }

    // ---------------- test hooks ----------------

    internal fun invalidateCacheForTest() = store.invalidateCacheForTest()
}
