package com.dev.koru.service

import com.dev.koru.db.NativeInterval
import com.dev.koru.db.NativeProfile
import com.google.common.truth.Truth.assertThat
import java.util.Calendar
import java.util.TimeZone
import org.junit.Test

/**
 * Tests di [SkipAllowancePolicy.sessionWindow], il pezzo che decide QUANDO il
 * budget di skip di un profilo si ricarica.
 *
 * La sessione è un intervallo assoluto `[start, end)` e non un'etichetta
 * derivata dagli orari configurati: è questa scelta che rende il budget immune
 * alle riscritture della fascia oraria (spostare l'inizio da 20:00 a 19:00 è
 * un *rafforzamento*, quindi non passa dalla sfida di sblocco — ma non deve
 * nemmeno regalare skip). Qui si verifica che la finestra prodotta sia quella
 * giusta; che una finestra riscritta non apra una sessione nuova è
 * `SkipAllowanceStoreTest`.
 *
 * Puro: il "adesso" è iniettato con un [Calendar] fissato, quindi il risultato
 * non dipende da quando gira la suite.
 */
class SkipAllowancePolicyTest {

    private val tz: TimeZone = TimeZone.getTimeZone("Europe/Rome")

    /// Un [Calendar] al giorno/ora dati, timezone fissa (niente dipendenza
    /// dalla macchina che esegue i test).
    private fun at(day: Int, hour: Int, minute: Int = 0): Calendar =
        Calendar.getInstance(tz).apply {
            clear()
            set(2026, Calendar.SEPTEMBER, day, hour, minute, 0)
        }

    private fun midnightOf(day: Int): Long = at(day, 0).timeInMillis

    private fun profile(
        typeCombinations: Int = 1, // PROFILE_TYPE_TIME
        skipAllowance: Int = 3,
    ) = NativeProfile(
        id = 7,
        title = "P",
        typeCombinations = typeCombinations,
        onConditions = 0,
        operator = 0,
        dayFlags = 127,
        blockNotifications = false,
        blockLaunch = false,
        isEnabled = true,
        isLocked = false,
        onUntil = 0L,
        lockedUntil = 0L,
        pausedUntil = 0L,
        blockingMode = 0,
        blockUnsupportedBrowsers = false,
        blockAdultContent = false,
        colorHex = "#5C8262",
        emoji = "X",
        skipAllowance = skipAllowance,
    )

    private fun interval(from: Int, to: Int) = NativeInterval(1, 7, from, to, true)

    private fun window(
        intervals: List<NativeInterval>,
        cal: Calendar,
        typeCombinations: Int = 1,
    ) = SkipAllowancePolicy.sessionWindow(
        profile = profile(typeCombinations = typeCombinations),
        intervals = intervals,
        cal = cal,
    )

    private val hour = 3_600_000L

    // ---------- fallback giornaliero ----------

    @Test
    fun `nessuna fascia oraria da' una sessione lunga un giorno`() {
        val w = window(emptyList(), at(6, 10))
        assertThat(w.startWall).isEqualTo(midnightOf(6))
        assertThat(w.endWall).isEqualTo(midnightOf(7))
    }

    @Test
    fun `profilo senza il tipo TIME ignora le fasce`() {
        val w = window(listOf(interval(1200, 1380)), at(6, 21), typeCombinations = 0)
        assertThat(w.startWall).isEqualTo(midnightOf(6))
    }

    @Test
    fun `fuori da ogni fascia ricade sulla sessione giornaliera`() {
        // Il profilo non sarebbe attivo qui, ma la finestra deve restare
        // definita: il path caldo non deve poter ottenere una sessione nulla.
        val w = window(listOf(interval(1200, 1380)), at(6, 10))
        assertThat(w.startWall).isEqualTo(midnightOf(6))
    }

    @Test
    fun `una fascia 24h vale come sessione giornaliera`() {
        val w = window(listOf(interval(0, 0)), at(6, 1))
        assertThat(w.startWall).isEqualTo(midnightOf(6))
        assertThat(w.endWall).isEqualTo(midnightOf(7))
    }

    @Test
    fun `una fascia 24h mescolata a una oraria tiene la sessione giornaliera`() {
        // Con la 24h il profilo è attivo SEMPRE: se la sessione oscillasse fra
        // la forma giornaliera e quella a finestra, il budget si ricaricherebbe
        // due volte al giorno (all'inizio della fascia e alla sua fine).
        val slots = listOf(interval(0, 0), interval(1200, 1380))
        val morning = window(slots, at(6, 10))
        val evening = window(slots, at(6, 21))
        assertThat(morning).isEqualTo(evening)
        assertThat(morning.startWall).isEqualTo(midnightOf(6))
    }

    // ---------- sessione = finestra ----------

    @Test
    fun `dentro una fascia la sessione va dall'inizio alla fine di quella fascia`() {
        val w = window(listOf(interval(1200, 1380)), at(6, 21)) // 20:00-23:00, ora 21:00
        assertThat(w.startWall).isEqualTo(at(6, 20).timeInMillis)
        assertThat(w.endWall).isEqualTo(at(6, 23).timeInMillis)
    }

    @Test
    fun `due momenti della stessa fascia condividono la sessione`() {
        val slots = listOf(interval(1200, 1380))
        assertThat(window(slots, at(6, 20, 1))).isEqualTo(window(slots, at(6, 22, 59)))
    }

    @Test
    fun `fasce diverse dello stesso giorno sono sessioni diverse`() {
        val slots = listOf(interval(480, 720), interval(1200, 1380))
        val morning = window(slots, at(6, 9))
        val evening = window(slots, at(6, 21))
        assertThat(morning).isNotEqualTo(evening)
        // E la sera comincia dopo la fine della mattina: è ciò che rende il
        // secondo budget legittimo (vedi SkipAllowanceStore.startsNewSession).
        assertThat(evening.startWall).isAtLeast(morning.endWall)
    }

    // ---------- cross-midnight ----------

    @Test
    fun `dopo mezzanotte la sessione resta quella iniziata ieri`() {
        val night = listOf(interval(1320, 360)) // 22:00 -> 06:00
        val before = window(night, at(6, 23))
        val after = window(night, at(7, 1))
        assertThat(before).isEqualTo(after)
        assertThat(before.startWall).isEqualTo(at(6, 22).timeInMillis)
        assertThat(before.endWall).isEqualTo(at(7, 6).timeInMillis)
    }

    @Test
    fun `la notte dopo e' una sessione nuova`() {
        val night = listOf(interval(1320, 360))
        val tonight = window(night, at(6, 23))
        val tomorrow = window(night, at(7, 23))
        assertThat(tomorrow.startWall).isAtLeast(tonight.endWall)
    }

    @Test
    fun `fra fasce sovrapposte vince quella iniziata prima`() {
        // 23:00->07:00 e 06:00->09:00: alle 06:30 siamo dentro entrambe.
        // Scegliere la seconda spezzerebbe la notte in due budget alle 06:00.
        val slots = listOf(interval(1380, 420), interval(360, 540))
        val night = window(slots, at(7, 2))
        val overlap = window(slots, at(7, 6, 30))
        assertThat(overlap).isEqualTo(night)
        assertThat(overlap.startWall).isEqualTo(at(6, 23).timeInMillis)
    }

    @Test
    fun `l'ordine delle fasce non cambia la sessione`() {
        val slots = listOf(interval(480, 720), interval(600, 900))
        assertThat(window(slots, at(6, 11))).isEqualTo(window(slots.reversed(), at(6, 11)))
    }

    // ---------- stato derivato ----------

    @Test
    fun `remaining ed exhausted seguono allowance e consumo`() {
        val session = SessionWindow(0L, hour)
        val state = SkipAllowanceState(profileId = 7, session = session, allowance = 2, used = 1)
        assertThat(state.remaining).isEqualTo(1)
        assertThat(state.exhausted).isFalse()
        assertThat(state.copy(used = 2).exhausted).isTrue()
        // Consumi oltre il tetto non devono produrre un "rimangono -1".
        assertThat(state.copy(used = 5).remaining).isEqualTo(0)
    }

    @Test
    fun `allowance zero e' esaurito in partenza`() {
        val state = SkipAllowanceState(7, SessionWindow(0L, hour), allowance = 0, used = 0)
        assertThat(state.exhausted).isTrue()
        assertThat(state.unlimited).isFalse()
    }

    // ---------- merge sull'overlay del cap ----------

    @Test
    fun `merge senza stato lascia config e policy intatte`() {
        val (config, policy) = SkipAllowancePolicy.mergeSkipAllowance(
            policy = BypassPolicy(countToday = 2),
            config = com.dev.koru.overlay.OverlayConfig.DEFAULT,
            state = null,
        )
        assertThat(config).isEqualTo(com.dev.koru.overlay.OverlayConfig.DEFAULT)
        assertThat(policy.countToday).isEqualTo(2)
        assertThat(policy.skipAllowance).isNull()
    }

    @Test
    fun `merge con budget esaurito toglie l'Open anyway al cap`() {
        val exhausted = SkipAllowanceState(7, SessionWindow(0L, hour), allowance = 1, used = 1)
        val (config, policy) = SkipAllowancePolicy.mergeSkipAllowance(
            policy = BypassPolicy(countdownSecondsOverride = 60),
            config = com.dev.koru.overlay.OverlayConfig.DEFAULT,
            state = exhausted,
        )
        assertThat(config.allowBypassAfterCountdown).isFalse()
        assertThat(policy.skipAllowance).isEqualTo(exhausted)
        // La frizione progressiva del cap non viene persa dal merge.
        assertThat(policy.countdownSecondsOverride).isEqualTo(60)
    }

    @Test
    fun `merge con budget residuo lascia passare ma attacca lo stato`() {
        val state = SkipAllowanceState(7, SessionWindow(0L, hour), allowance = 2, used = 0)
        val (config, policy) = SkipAllowancePolicy.mergeSkipAllowance(
            policy = BypassPolicy(),
            config = com.dev.koru.overlay.OverlayConfig.DEFAULT,
            state = state,
        )
        assertThat(config.allowBypassAfterCountdown).isTrue()
        assertThat(policy.skipAllowance).isEqualTo(state)
    }
}
