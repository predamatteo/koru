package com.dev.koru.service

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import com.dev.koru.db.NativeInterval
import com.dev.koru.db.NativeProfile
import com.dev.koru.overlay.OverlayConfig
import com.google.common.truth.Truth.assertThat
import java.io.File
import java.util.Calendar
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * Tests di [SkipAllowanceStore] e del builder di overlay in
 * [SkipAllowancePolicy].
 *
 * Due gruppi:
 *  - la parte PURA ([SkipAllowanceStore.startsNewSession]): quando un token
 *    nuovo vale davvero come sessione nuova. È qui che vive la difesa contro
 *    l'orologio spostato;
 *  - il roundtrip su file + il (config, policy) che l'overlay riceve: tetto
 *    esaurito ⇒ niente "Open anyway", che è l'unica cosa che l'utente vede.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class SkipAllowanceStoreTest {

    private val fileName = "koru_skip_counts.json"
    private val token = "w:2026-09-06:1200"

    private val ctx: Context
        get() = ApplicationProvider.getApplicationContext()

    @Before
    fun setUp() = clearState()

    @After
    fun tearDown() = clearState()

    private fun clearState() {
        File(ctx.filesDir, fileName).delete()
        File(ctx.filesDir, "$fileName.tmp").delete()
        File(ctx.filesDir, "$fileName.lock").delete()
        SkipAllowanceStore.invalidateCacheForTest()
    }

    private fun profile(skipAllowance: Int, typeCombinations: Int = 0) = NativeProfile(
        id = 42,
        title = "Sera",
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

    // ---------- contatore ----------

    @Test
    fun `senza file nessuno skip risulta speso`() {
        assertThat(SkipAllowanceStore.usedFor(ctx, 42, token)).isEqualTo(0)
    }

    @Test
    fun `consume incrementa e persiste`() {
        assertThat(SkipAllowanceStore.consume(ctx, 42, token)).isEqualTo(1)
        assertThat(SkipAllowanceStore.consume(ctx, 42, token)).isEqualTo(2)
        assertThat(SkipAllowanceStore.usedFor(ctx, 42, token)).isEqualTo(2)
    }

    @Test
    fun `profili diversi hanno budget indipendenti`() {
        SkipAllowanceStore.consume(ctx, 42, token)
        SkipAllowanceStore.consume(ctx, 42, token)
        SkipAllowanceStore.consume(ctx, 43, token)
        assertThat(SkipAllowanceStore.usedFor(ctx, 42, token)).isEqualTo(2)
        assertThat(SkipAllowanceStore.usedFor(ctx, 43, token)).isEqualTo(1)
    }

    @Test
    fun `clear riporta il profilo a budget pieno`() {
        SkipAllowanceStore.consume(ctx, 42, token)
        SkipAllowanceStore.clear(ctx, 42)
        assertThat(SkipAllowanceStore.usedFor(ctx, 42, token)).isEqualTo(0)
    }

    // ---------- rollover di sessione (parte pura) ----------

    private fun entry(count: Int, wall: Long = 1_000_000L, elapsed: Long = 500_000L) =
        SkipAllowanceStore.Entry("w:2026-09-06:1200", count, wall, elapsed)

    @Test
    fun `stesso token non apre una sessione nuova`() {
        assertThat(
            SkipAllowanceStore.startsNewSession(entry(2), token, 1_100_000L, 600_000L),
        ).isFalse()
    }

    @Test
    fun `token nuovo con orologi coerenti apre una sessione nuova`() {
        val used = SkipAllowanceStore.resolveUsed(
            entry(3), "w:2026-09-07:1200", 1_000_000L + 86_400_000L, 500_000L + 86_400_000L,
        )
        assertThat(used).isEqualTo(0)
    }

    @Test
    fun `token nuovo con la data spostata in avanti NON azzera il budget`() {
        // L'attacco: resto dentro la stessa fascia oraria ma sposto il giorno,
        // così il token cambia. Il clock monotonico non segue → niente reset.
        val used = SkipAllowanceStore.resolveUsed(
            entry(3), "w:2026-09-07:1200", 1_000_000L + 86_400_000L, 500_000L + 30_000L,
        )
        assertThat(used).isEqualTo(3)
    }

    @Test
    fun `entry senza baseline temporale accetta il cambio di sessione`() {
        val used = SkipAllowanceStore.resolveUsed(
            entry(3, wall = 0L, elapsed = 0L), "w:2026-09-07:1200", 9_999_999L, 60_000L,
        )
        assertThat(used).isEqualTo(0)
    }

    // ---------- overlay ----------

    private fun buildOverlay(skipAllowance: Int) = SkipAllowancePolicy.buildProfileBlockOverlay(
        context = ctx,
        profile = profile(skipAllowance),
        intervals = emptyList<NativeInterval>(),
        baseConfig = OverlayConfig.DEFAULT,
        cal = Calendar.getInstance(),
    )

    @Test
    fun `profilo senza tetto lascia l'overlay identico a prima`() {
        val (config, policy) = buildOverlay(SkipAllowancePolicy.UNLIMITED)
        assertThat(config).isEqualTo(OverlayConfig.DEFAULT)
        assertThat(policy.skipAllowance).isNull()
        assertThat(config.allowBypassAfterCountdown).isTrue()
    }

    @Test
    fun `allowance zero toglie l'Open anyway`() {
        val (config, policy) = buildOverlay(0)
        assertThat(config.allowBypassAfterCountdown).isFalse()
        assertThat(policy.skipAllowance?.exhausted).isTrue()
    }

    @Test
    fun `allowance zero non tocca il file dei contatori`() {
        buildOverlay(0)
        assertThat(File(ctx.filesDir, fileName).exists()).isFalse()
    }

    @Test
    fun `il tetto si esaurisce dopo il numero di skip concessi`() {
        val (first, firstPolicy) = buildOverlay(2)
        assertThat(first.allowBypassAfterCountdown).isTrue()
        assertThat(firstPolicy.skipAllowance?.remaining).isEqualTo(2)

        SkipAllowancePolicy.consume(ctx, firstPolicy.skipAllowance!!)
        assertThat(buildOverlay(2).second.skipAllowance?.remaining).isEqualTo(1)

        SkipAllowancePolicy.consume(ctx, buildOverlay(2).second.skipAllowance!!)
        val (exhausted, policy) = buildOverlay(2)
        assertThat(exhausted.allowBypassAfterCountdown).isFalse()
        assertThat(policy.skipAllowance?.remaining).isEqualTo(0)
    }

    @Test
    fun `un profilo senza tetto non consuma nulla`() {
        val state = SkipAllowanceState(
            profileId = 42,
            sessionToken = token,
            allowance = SkipAllowancePolicy.UNLIMITED,
            used = 0,
        )
        SkipAllowancePolicy.consume(ctx, state)
        assertThat(SkipAllowanceStore.usedFor(ctx, 42, token)).isEqualTo(0)
    }

    @Test
    fun `il tetto sovrascrive un overlay config che consentiva il bypass`() {
        val custom = OverlayConfig.DEFAULT.copy(allowBypassAfterCountdown = true)
        val (config, _) = SkipAllowancePolicy.buildProfileBlockOverlay(
            context = ctx,
            profile = profile(0),
            intervals = emptyList(),
            baseConfig = custom,
        )
        assertThat(config.allowBypassAfterCountdown).isFalse()
    }
}
