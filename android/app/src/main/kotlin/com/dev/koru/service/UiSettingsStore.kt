package com.dev.koru.service

import android.content.Context
import android.util.Log
import org.json.JSONObject

/**
 * Impostazioni UI **globali** leggibili anche dal motore di enforcement: il
 * font scelto dall'utente e la durata minima del countdown, entrambi usati
 * dall'overlay di blocco nativo.
 *
 * Perché uno store dedicato e non [com.dev.koru.overlay.OverlayConfig]:
 * OverlayConfig è per-app-per-profilo (serializzato in `app_profile_relations`),
 * mentre queste sono preferenze globali uniche. Metterle lì significherebbe
 * duplicarle su ogni relazione e non coprirebbero i default. Hive (dove le
 * preferenze vivono lato Flutter) non è leggibile dal motore di blocco nativo.
 *
 * ARCH-03 — su [FileBackedStore] come gli altri store cross-process (pattern di
 * [BypassCountStore]): il main process scrive (via `ProfileMethodChannel.
 * setActiveFontId` / `setOverlayCountdownSeconds`), il motore di blocco nativo
 * legge in [OverlayManager].
 *
 * File: `filesDir/koru_ui_settings.json` →
 * `{"activeFontId": 2, "overlayCountdownSeconds": 8}`.
 *
 * La chiave `reelCounterEnabled` è stata RITIRATA: il contatore di reel è
 * sempre attivo e non ha più un interruttore. I file scritti da versioni
 * precedenti la contengono ancora; nessuno la legge e viene persa alla prima
 * riscrittura, il che è esattamente ciò che vogliamo (nessuno deve poter
 * restare con il contatore spento da una preferenza vecchia).
 */
object UiSettingsStore {
    private const val TAG = "UiSettingsStore"
    private const val FILE_NAME = "koru_ui_settings.json"
    private const val KEY_FONT_ID = "activeFontId"
    private const val KEY_OVERLAY_COUNTDOWN_SECONDS = "overlayCountdownSeconds"
    private const val KEY_DAILY_REEL_LIMIT = "dailyReelLimit"

    /// id 0 = System font (mirror di `KoruFont.system`, font_catalog.dart).
    const val DEFAULT_FONT_ID = 0

    /// Durata minima del countdown dell'overlay, in secondi. È un **pavimento**:
    /// [com.dev.koru.service.BlockedScreen] alza a questo valore sia il
    /// countdown di [com.dev.koru.overlay.OverlayConfig] sia l'override della
    /// frizione progressiva, mai il contrario. Con il default 8 il
    /// comportamento è identico a prima che la preferenza esistesse.
    ///
    /// Mirror di `kOverlayCountdownMinSeconds` /`kOverlayCountdownDefaultSeconds`
    /// in `lib/presentation/providers/overlay_countdown_provider.dart`: la UI
    /// non offre valori sotto il minimo, ma il clamp vive anche qui perché
    /// questo store è ciò che l'enforcement legge davvero.
    const val MIN_OVERLAY_COUNTDOWN_SECONDS = 8
    const val DEFAULT_OVERLAY_COUNTDOWN_SECONDS = MIN_OVERLAY_COUNTDOWN_SECONDS

    internal data class State(
        val activeFontId: Int,
        val overlayCountdownSeconds: Int,
        val dailyReelLimit: Int = 0,
    ) {
        companion object {
            val DEFAULT = State(DEFAULT_FONT_ID, DEFAULT_OVERLAY_COUNTDOWN_SECONDS)
        }
    }

    private val store = FileBackedStore(
        fileName = FILE_NAME,
        codec = object : FileBackedStore.Codec<State> {
            override fun serialize(value: State): String = JSONObject()
                .put(KEY_FONT_ID, value.activeFontId)
                .put(KEY_OVERLAY_COUNTDOWN_SECONDS, value.overlayCountdownSeconds)
                .put(KEY_DAILY_REEL_LIMIT, value.dailyReelLimit)
                .toString()

            override fun deserialize(raw: String): State = JSONObject(raw).let { obj ->
                State(
                    activeFontId = obj.optInt(KEY_FONT_ID, DEFAULT_FONT_ID),
                    // Chiave assente = file scritto da una versione precedente
                    // alla preferenza: default, non zero.
                    overlayCountdownSeconds = obj
                        .optInt(
                            KEY_OVERLAY_COUNTDOWN_SECONDS,
                            DEFAULT_OVERLAY_COUNTDOWN_SECONDS,
                        )
                        .coerceAtLeast(MIN_OVERLAY_COUNTDOWN_SECONDS),
                    dailyReelLimit = obj.optInt(KEY_DAILY_REEL_LIMIT, 0).coerceAtLeast(0),
                )
            }
        },
        // File assente/corrotto ⇒ default. Non è enforcement: al massimo
        // l'overlay usa il font di sistema e il countdown minimo.
        corruptFallback = { State.DEFAULT },
    )

    /// Font id corrente (0-4). Read cache-ata, sicura sull'hot path dell'overlay.
    fun activeFontId(context: Context): Int =
        try {
            store.read(context).activeFontId
        } catch (e: Exception) {
            Log.w(TAG, "Failed to read ui settings; default font", e)
            DEFAULT_FONT_ID
        }

    /// Pavimento del countdown dell'overlay, in secondi (≥
    /// [MIN_OVERLAY_COUNTDOWN_SECONDS]). Read cache-ata, sicura sull'hot path.
    /// Su errore torna il default: una lettura fallita non deve poter
    /// **accorciare** la frizione.
    fun overlayCountdownSeconds(context: Context): Int =
        try {
            store.read(context).overlayCountdownSeconds
                .coerceAtLeast(MIN_OVERLAY_COUNTDOWN_SECONDS)
        } catch (e: Exception) {
            Log.w(TAG, "Failed to read ui settings; default overlay countdown", e)
            DEFAULT_OVERLAY_COUNTDOWN_SECONDS
        }

    /// Persiste il font scelto (chiamato dal main process al cambio preferenza).
    /// Ritorna true se la scrittura è andata a buon fine. Legge-modifica-scrive
    /// così non azzera le altre preferenze del file.
    fun setActiveFontId(context: Context, fontId: Int): Boolean =
        store.mutate(context) { it.copy(activeFontId = fontId) }

    /// Persiste il countdown minimo scelto (chiamato dal main process). Il
    /// valore è clampato al minimo: nessun caller — nemmeno un channel
    /// malformato — può portare la frizione sotto la soglia.
    fun setOverlayCountdownSeconds(context: Context, seconds: Int): Boolean =
        store.mutate(context) {
            it.copy(
                overlayCountdownSeconds =
                    seconds.coerceAtLeast(MIN_OVERLAY_COUNTDOWN_SECONDS),
            )
        }

    /// Reel al giorno (tutte le sorgenti insieme) oltre i quali il motore chiude
    /// Reels e Shorts. 0 = nessun limite. A differenza delle altre preferenze
    /// non è rispecchiata da Hive: questo file ne è l'unica copia.
    fun dailyReelLimit(context: Context): Int =
        try {
            store.read(context).dailyReelLimit
        } catch (e: Exception) {
            Log.w(TAG, "Failed to read ui settings; no reel limit", e)
            0
        }

    fun setDailyReelLimit(context: Context, limit: Int): Boolean =
        store.mutate(context) { it.copy(dailyReelLimit = limit.coerceAtLeast(0)) }

    // ---------------- test hooks ----------------

    internal fun invalidateCacheForTest() = store.invalidateCacheForTest()
}
