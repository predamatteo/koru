package com.dev.koru.service

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import com.dev.koru.overlay.BlockReason
import com.google.common.truth.Truth.assertThat
import java.io.File
import java.util.concurrent.atomic.AtomicReference
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * Il gate del budget di skip nel punto in cui un bypass viene DAVVERO concesso:
 * [OverlayManager.handleBypassChosen].
 *
 * È il test che la prima versione della feature non aveva, e che avrebbe
 * mostrato il buco: allora il tetto era imposto solo dal flag
 * `allowBypassAfterCountdown` sulla config dell'overlay, e il ramo
 * `BYPASS_EXPIRED` (il prompt "Time's up", raggiungibile restando dentro
 * l'app e lasciando scadere il bypass) non lo leggeva affatto. Il conteggio
 * saliva, nessuno lo guardava, e si poteva rinnovare all'infinito.
 *
 * Qui si verifica la proprietà che conta a prescindere dalla UI: **a budget
 * esaurito non viene marcato alcun bypass**, qualunque sia il reason del blocco.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class OverlaySkipGateTest {

    private val pkg = "com.instagram.android"
    private val profileId = 42
    private val session = SessionWindow(1_000_000_000L, 1_000_010_800_000L)

    private lateinit var manager: OverlayManager

    private val ctx: Context
        get() = ApplicationProvider.getApplicationContext()

    @Before
    fun setUp() {
        clearState()
        manager = OverlayManager(ctx)
    }

    @After
    fun tearDown() = clearState()

    private fun clearState() {
        File(ctx.filesDir, "koru_bypasses.json").delete()
        File(ctx.filesDir, "koru_skip_counts.json").delete()
        File(ctx.filesDir, "koru_skip_counts.json.tmp").delete()
        File(ctx.filesDir, "koru_skip_counts.json.lock").delete()
        SkipAllowanceStore.invalidateCacheForTest()
        val field = BypassStore::class.java.getDeclaredField("cache")
        field.isAccessible = true
        @Suppress("UNCHECKED_CAST")
        (field.get(BypassStore) as AtomicReference<Any?>).set(null)
    }

    private fun policy(allowance: Int, used: Int = 0) = BypassPolicy(
        skipAllowance = SkipAllowanceState(profileId, session, allowance, used),
    )

    private fun showBlock(
        reason: BlockReason = BlockReason.APP_BLOCKED,
        allowance: Int,
        used: Int = 0,
    ) = manager.show(
        packageName = pkg,
        appLabel = "Instagram",
        profileTitle = "Sera",
        reason = reason,
        bypassPolicy = policy(allowance, used),
    )

    @Test
    fun `col budget disponibile il bypass viene concesso`() {
        showBlock(allowance = 2)
        manager.handleBypassChosen(5L * 60_000L)
        assertThat(OverlayManager.isBypassed(pkg)).isTrue()
        assertThat(manager.isSkipDenied()).isFalse()
    }

    @Test
    fun `il secondo skip su un tetto di uno viene rifiutato`() {
        showBlock(allowance = 1)
        manager.handleBypassChosen(5L * 60_000L)
        OverlayManager.revokeAllBypasses()

        showBlock(allowance = 1)
        manager.handleBypassChosen(5L * 60_000L)
        assertThat(OverlayManager.isBypassed(pkg)).isFalse()
        assertThat(manager.isSkipDenied()).isTrue()
        // Nemmeno lo stato "sto lanciando l'app": non c'è nessun lancio.
        assertThat(manager.isLaunching()).isFalse()
    }

    @Test
    fun `il tetto vale anche sul prompt di estensione`() {
        // IL buco della prima versione: l'utente resta dentro l'app, il bypass
        // scade, il prompt "Time's up" offre di estendere. Se il gate stesse
        // nella UI del blocco "entry" — l'unica che leggeva il flag — questo
        // ramo lo scavalcherebbe per sempre.
        showBlock(allowance = 1)
        manager.handleBypassChosen(1L * 60_000L)
        OverlayManager.revokeAllBypasses()

        showBlock(reason = BlockReason.BYPASS_EXPIRED, allowance = 1)
        manager.handleBypassChosen(30L * 60_000L)
        assertThat(OverlayManager.isBypassed(pkg)).isFalse()
        assertThat(manager.isSkipDenied()).isTrue()
    }

    @Test
    fun `un tetto a zero rifiuta anche il primo tentativo`() {
        showBlock(allowance = 0)
        manager.handleBypassChosen(5L * 60_000L)
        assertThat(OverlayManager.isBypassed(pkg)).isFalse()
        assertThat(manager.isSkipDenied()).isTrue()
    }

    @Test
    fun `senza tetto il comportamento resta quello storico`() {
        manager.show(pkg, "Instagram", "Sera", reason = BlockReason.APP_BLOCKED)
        manager.handleBypassChosen(5L * 60_000L)
        assertThat(OverlayManager.isBypassed(pkg)).isTrue()
        assertThat(manager.isSkipDenied()).isFalse()
    }

    @Test
    fun `un nuovo blocco azzera lo stato di rifiuto`() {
        showBlock(allowance = 0)
        manager.handleBypassChosen(5L * 60_000L)
        assertThat(manager.isSkipDenied()).isTrue()

        // Sessione dopo (budget tornato): la schermata non deve restare
        // inchiodata sul lucchetto del blocco precedente.
        manager.show(
            packageName = pkg,
            appLabel = "Instagram",
            profileTitle = "Sera",
            reason = BlockReason.APP_BLOCKED,
            bypassPolicy = BypassPolicy(
                skipAllowance = SkipAllowanceState(
                    profileId,
                    SessionWindow(1_000_097_200_000L, 1_000_108_000_000L),
                    allowance = 1,
                    used = 0,
                ),
            ),
        )
        assertThat(manager.isSkipDenied()).isFalse()
        manager.handleBypassChosen(5L * 60_000L)
        assertThat(OverlayManager.isBypassed(pkg)).isTrue()
    }
}
