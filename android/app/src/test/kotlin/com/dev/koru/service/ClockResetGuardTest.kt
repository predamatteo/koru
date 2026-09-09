package com.dev.koru.service

import com.google.common.truth.Truth.assertThat
import org.junit.Test

/**
 * Tests di [ClockResetGuard], la guardia monotonica condivisa fra la frizione
 * progressiva del cap ([BypassCountStore.decideDay]) e il budget di skip dei
 * profili ([SkipAllowancePolicy]).
 *
 * La proprietà da difendere è UNA: il reset di un contatore si concede solo se
 * il tempo trascorso è credibile. In caso di dubbio si nega — negare significa
 * più frizione, concedere significa regalare all'utente il modo di azzerare i
 * propri limiti spostando l'orologio.
 *
 * `BypassCountDecideDayTest` / `BypassCountDecideDaySec05Test` restano il
 * contratto end-to-end lato cap: questi test coprono la regola nuda.
 */
class ClockResetGuardTest {

    private val tol = ClockResetGuard.TIME_DRIFT_TOLERANCE_MS
    private val maxOff = ClockResetGuard.MAX_PLAUSIBLE_OFF_MS

    private fun allows(wallDelta: Long, elapsedDelta: Long): Boolean =
        ClockResetGuard.allowsReset(
            lastWall = 1_000_000L,
            lastElapsed = 500_000L,
            nowWall = 1_000_000L + wallDelta,
            nowElapsed = 500_000L + elapsedDelta,
        )

    // ---------- stesso boot ----------

    @Test
    fun `orologi coerenti concedono il reset`() {
        assertThat(allows(wallDelta = 12 * 3_600_000L, elapsedDelta = 12 * 3_600_000L)).isTrue()
    }

    @Test
    fun `deriva dentro la tolleranza concede il reset`() {
        // Un'ora di DST + qualche secondo di NTP non è un attacco.
        assertThat(allows(wallDelta = 3_600_000L + 5_000L, elapsedDelta = 0L)).isTrue()
    }

    @Test
    fun `salto in avanti del wall oltre la tolleranza nega il reset`() {
        // L'attacco classico: data spostata a domani per riavere il budget.
        assertThat(allows(wallDelta = 24 * 3_600_000L, elapsedDelta = 60_000L)).isFalse()
    }

    @Test
    fun `salto all'indietro del wall nega il reset`() {
        assertThat(allows(wallDelta = -(tol + 1), elapsedDelta = 60_000L)).isFalse()
    }

    // ---------- attraverso un reboot ----------

    @Test
    fun `reboot con avanzamento wall plausibile concede il reset`() {
        // elapsedRealtime regredito = reboot; 10h di spegnimento sono normali.
        assertThat(
            ClockResetGuard.allowsReset(
                lastWall = 1_000_000L,
                lastElapsed = 9_000_000L,
                nowWall = 1_000_000L + 10 * 3_600_000L,
                nowElapsed = 30_000L,
            ),
        ).isTrue()
    }

    @Test
    fun `reboot con salto wall oltre il tempo spento plausibile nega il reset`() {
        assertThat(
            ClockResetGuard.allowsReset(
                lastWall = 1_000_000L,
                lastElapsed = 9_000_000L,
                nowWall = 1_000_000L + maxOff + 1,
                nowElapsed = 30_000L,
            ),
        ).isFalse()
    }

    @Test
    fun `reboot con wall riportato indietro nega il reset`() {
        assertThat(
            ClockResetGuard.allowsReset(
                lastWall = 1_000_000L,
                lastElapsed = 9_000_000L,
                nowWall = 900_000L,
                nowElapsed = 30_000L,
            ),
        ).isFalse()
    }
}
