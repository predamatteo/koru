package com.dev.koru.service

import com.dev.koru.db.NativeInterval
import com.dev.koru.db.NativeProfile
import com.google.common.truth.Truth.assertThat
import org.junit.Test

/**
 * Tests di [SkipAllowancePolicy.sessionToken], il pezzo che decide QUANDO il
 * budget di skip di un profilo si ricarica.
 *
 * Le due proprietà che contano:
 *  - una notte a cavallo della mezzanotte è UNA sessione, non due (altrimenti
 *    un profilo 22:00→06:00 raddoppia gli skip a mezzanotte, che è proprio
 *    l'ora in cui servirebbe più attrito);
 *  - un profilo senza vincolo orario ricade sul giorno, altrimenti il primo
 *    esaurimento del budget sarebbe per sempre.
 *
 * Puro: nessun clock di sistema, nessun Robolectric — date e minuti sono
 * iniettati, quindi il risultato non dipende da quando gira la suite.
 */
class SkipAllowancePolicyTest {

    private val today = "2026-09-06"
    private val yesterday = "2026-09-05"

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

    private fun token(
        intervals: List<NativeInterval>,
        nowMinutes: Int,
        typeCombinations: Int = 1,
    ) = SkipAllowancePolicy.sessionToken(
        profile = profile(typeCombinations = typeCombinations),
        intervals = intervals,
        todayDate = today,
        previousDate = yesterday,
        nowMinutesOfDay = nowMinutes,
    )

    // ---------- fallback giornaliero ----------

    @Test
    fun `nessuna fascia oraria ricade sulla sessione giornaliera`() {
        assertThat(token(emptyList(), nowMinutes = 600)).isEqualTo("d:$today")
    }

    @Test
    fun `profilo senza il tipo TIME ignora le fasce`() {
        assertThat(
            token(listOf(interval(1200, 1380)), nowMinutes = 1250, typeCombinations = 0),
        ).isEqualTo("d:$today")
    }

    @Test
    fun `fascia 24h non ha un inizio significativo e vale come giornaliera`() {
        assertThat(token(listOf(interval(0, 0)), nowMinutes = 60)).isEqualTo("d:$today")
    }

    @Test
    fun `fuori da ogni fascia ricade sulla sessione giornaliera`() {
        // Il profilo non sarebbe attivo qui, ma il token deve restare definito:
        // il chiamante non deve poter ottenere un token nullo sul path caldo.
        assertThat(token(listOf(interval(1200, 1380)), nowMinutes = 600))
            .isEqualTo("d:$today")
    }

    // ---------- sessione = finestra ----------

    @Test
    fun `dentro una fascia il token porta data e minuto di inizio`() {
        assertThat(token(listOf(interval(1200, 1380)), nowMinutes = 1250))
            .isEqualTo("w:$today:1200")
    }

    @Test
    fun `due momenti della stessa fascia condividono la sessione`() {
        val a = token(listOf(interval(1200, 1380)), nowMinutes = 1201)
        val b = token(listOf(interval(1200, 1380)), nowMinutes = 1379)
        assertThat(a).isEqualTo(b)
    }

    @Test
    fun `fasce diverse dello stesso giorno sono sessioni diverse`() {
        val slots = listOf(interval(480, 720), interval(1200, 1380))
        assertThat(token(slots, nowMinutes = 500))
            .isNotEqualTo(token(slots, nowMinutes = 1250))
    }

    // ---------- cross-midnight ----------

    @Test
    fun `dopo mezzanotte la sessione resta quella iniziata ieri`() {
        val night = listOf(interval(1320, 360)) // 22:00 → 06:00
        val beforeMidnight = token(night, nowMinutes = 1380) // 23:00
        val afterMidnight = token(night, nowMinutes = 60) // 01:00
        assertThat(beforeMidnight).isEqualTo("w:$today:1320")
        assertThat(afterMidnight).isEqualTo("w:$yesterday:1320")
    }

    @Test
    fun `la notte non si spezza in due budget`() {
        // Stessa notte vista dal giorno dopo: il token del 01:00 di oggi deve
        // coincidere con quello delle 23:00 di IERI, non aprirne uno nuovo.
        val night = listOf(interval(1320, 360))
        val at01Today = SkipAllowancePolicy.sessionToken(
            profile = profile(),
            intervals = night,
            todayDate = today,
            previousDate = yesterday,
            nowMinutesOfDay = 60,
        )
        val at23Yesterday = SkipAllowancePolicy.sessionToken(
            profile = profile(),
            intervals = night,
            todayDate = yesterday,
            previousDate = "2026-09-04",
            nowMinutesOfDay = 1380,
        )
        assertThat(at01Today).isEqualTo(at23Yesterday)
    }

    // ---------- determinismo ----------

    @Test
    fun `l'ordine delle fasce non cambia il token`() {
        val a = listOf(interval(480, 720), interval(600, 900))
        assertThat(token(a, nowMinutes = 650)).isEqualTo(token(a.reversed(), nowMinutes = 650))
    }

    // ---------- stato derivato ----------

    @Test
    fun `remaining ed exhausted seguono allowance e consumo`() {
        val state = SkipAllowanceState(
            profileId = 7,
            sessionToken = "d:$today",
            allowance = 2,
            used = 1,
        )
        assertThat(state.remaining).isEqualTo(1)
        assertThat(state.exhausted).isFalse()
        assertThat(state.copy(used = 2).exhausted).isTrue()
        // Consumi oltre il tetto (skip perso e riconteggiato, race fra i due
        // path) non devono produrre un "rimangono -1".
        assertThat(state.copy(used = 5).remaining).isEqualTo(0)
    }

    @Test
    fun `allowance zero e' esaurito in partenza`() {
        val state = SkipAllowanceState(
            profileId = 7,
            sessionToken = "d:$today",
            allowance = 0,
            used = 0,
        )
        assertThat(state.exhausted).isTrue()
        assertThat(state.unlimited).isFalse()
    }
}
