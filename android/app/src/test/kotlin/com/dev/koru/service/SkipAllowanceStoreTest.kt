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
 * Tests di [SkipAllowanceStore]: il contatore degli skip e, soprattutto, il
 * punto in cui il tetto viene IMPOSTO.
 *
 * Tre gruppi:
 *  - [SkipAllowanceStore.tryConsume], il gate: concede finché c'è budget e poi
 *    smette. È l'unica difesa reale — il lucchetto sull'overlay serve a non
 *    offrire ciò che non verrà concesso, ma non è ciò che protegge;
 *  - [SkipAllowanceStore.startsNewSession], quando un budget si ricarica:
 *    difende sia dall'orologio spostato sia dalla fascia oraria riscritta;
 *  - il (config, policy) che l'overlay riceve, cioè quello che l'utente vede.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class SkipAllowanceStoreTest {

    private val fileName = "koru_skip_counts.json"

    /// Sessione "stasera 20:00-23:00" in millisecondi arbitrari ma coerenti.
    private val session = SessionWindow(1_000_000_000L, 1_000_010_800_000L)

    /// La sessione della sera dopo: comincia dopo la fine della precedente.
    private val nextSession = SessionWindow(1_000_097_200_000L, 1_000_108_000_000L)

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

    // ---------- il gate ----------

    @Test
    fun `tryConsume concede finche' c'e' budget e poi smette`() {
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 2)).isTrue()
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 2)).isTrue()
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 2)).isFalse()
        // E continua a rifiutare: un tentativo fallito non "sblocca" nulla.
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 2)).isFalse()
    }

    @Test
    fun `tryConsume con tetto zero non concede mai`() {
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 0)).isFalse()
        assertThat(File(ctx.filesDir, fileName).exists()).isFalse()
    }

    @Test
    fun `tryConsume illimitato concede senza scrivere`() {
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = -1)).isTrue()
        assertThat(File(ctx.filesDir, fileName).exists()).isFalse()
    }

    @Test
    fun `abbassare il tetto sotto gli skip gia' spesi chiude subito`() {
        SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 3)
        SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 3)
        // L'utente stringe il profilo a 1 skip: i due già spesi valgono.
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 1)).isFalse()
    }

    @Test
    fun `profili diversi hanno budget indipendenti`() {
        SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 1)
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 1)).isFalse()
        assertThat(SkipAllowanceStore.tryConsume(ctx, 43, session, allowance = 1)).isTrue()
    }

    @Test
    fun `la sessione dopo restituisce il budget`() {
        SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 1)
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 1)).isFalse()
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, nextSession, allowance = 1)).isTrue()
    }

    @Test
    fun `clear riporta il profilo a budget pieno`() {
        SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 1)
        SkipAllowanceStore.clear(ctx, 42)
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 1)).isTrue()
    }

    // ---------- contatore ----------

    @Test
    fun `senza file nessuno skip risulta speso`() {
        assertThat(SkipAllowanceStore.syncSession(ctx, 42, session)).isEqualTo(0)
    }

    @Test
    fun `syncSession riporta gli skip spesi nella sessione corrente`() {
        SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 3)
        SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 3)
        assertThat(SkipAllowanceStore.syncSession(ctx, 42, session)).isEqualTo(2)
    }

    @Test
    fun `syncSession azzera quando la sessione e' cambiata`() {
        SkipAllowanceStore.tryConsume(ctx, 42, session, allowance = 3)
        assertThat(SkipAllowanceStore.syncSession(ctx, 42, nextSession)).isEqualTo(0)
    }

    // ---------- quando un budget si ricarica (parte pura) ----------

    private fun entry(
        count: Int,
        wall: Long = 1_000_000L,
        elapsed: Long = 500_000L,
        s: SessionWindow = session,
    ) = SkipAllowanceStore.Entry(s.startWall, s.endWall, count, wall, elapsed)

    @Test
    fun `stessa sessione non ricarica`() {
        assertThat(
            SkipAllowanceStore.startsNewSession(entry(2), session, 1_100_000L, 600_000L),
        ).isFalse()
    }

    @Test
    fun `una sessione successiva con orologi coerenti ricarica`() {
        assertThat(
            SkipAllowanceStore.startsNewSession(
                entry(3), nextSession, 1_000_000L + 86_400_000L, 500_000L + 86_400_000L,
            ),
        ).isTrue()
    }

    @Test
    fun `la data spostata in avanti NON ricarica`() {
        // Il wall salta di un giorno, il monotonico no: è l'orologio manomesso.
        assertThat(
            SkipAllowanceStore.startsNewSession(
                entry(3), nextSession, 1_000_000L + 86_400_000L, 500_000L + 30_000L,
            ),
        ).isFalse()
    }

    @Test
    fun `una finestra riscritta che si sovrappone NON ricarica`() {
        // L'utente sposta l'inizio della fascia da 20:00 a 19:00: la sessione
        // "nuova" comincia PRIMA della fine di quella in corso, quindi è la
        // stessa. È il caso che un'etichetta tipo "w:<data>:<ora>" non sapeva
        // distinguere, e che rendeva il tetto ricaricabile a comando —
        // per giunta con una modifica che RAFFORZA il profilo e che quindi non
        // passa (né deve passare) dalla sfida di sblocco.
        val anticipated = SessionWindow(session.startWall - 3_600_000L, session.endWall)
        assertThat(
            SkipAllowanceStore.startsNewSession(entry(2), anticipated, 1_100_000L, 600_000L),
        ).isFalse()
    }

    @Test
    fun `il toggle tutto il giorno non ricarica a meta' sessione`() {
        // "Tutto il giorno" produce la sessione giornaliera, che comincia a
        // mezzanotte: prima della fine della fascia in corso ⇒ stessa sessione.
        val daily = SessionWindow(session.startWall - 20 * 3_600_000L, session.startWall + 4 * 3_600_000L)
        assertThat(
            SkipAllowanceStore.startsNewSession(entry(2), daily, 1_100_000L, 600_000L),
        ).isFalse()
    }

    @Test
    fun `entry senza baseline temporale accetta la sessione nuova`() {
        assertThat(
            SkipAllowanceStore.startsNewSession(
                entry(3, wall = 0L, elapsed = 0L), nextSession, 9_999_999L, 60_000L,
            ),
        ).isTrue()
    }

    @Test
    fun `un cambio negato tiene il conteggio ma non congela per sempre`() {
        // Baseline "vecchia di cinque giorni e prima di un reboot": elapsed
        // enorme (l'uptime di allora) contro l'elapsed piccolo di adesso ⇒ ramo
        // reboot ⇒ salto wall oltre le 48h plausibili ⇒ cambio NEGATO.
        val fiveDaysAgo = System.currentTimeMillis() - 5L * 24 * 3_600_000L
        SkipAllowanceStore.writeEntryForTest(
            ctx,
            42,
            entry(count = 1, wall = fiveDaysAgo, elapsed = Long.MAX_VALUE / 2),
        )

        // Il conteggio sopravvive: il budget NON si ricarica.
        assertThat(SkipAllowanceStore.syncSession(ctx, 42, nextSession)).isEqualTo(1)

        // Ma la baseline è stata rinfrescata: senza, ogni confronto successivo
        // ricadrebbe per sempre nello stesso ramo e quel profilo non
        // concederebbe più uno skip nemmeno mesi dopo.
        val refreshed = SkipAllowanceStore.entryForTest(ctx, 42)!!
        assertThat(refreshed.count).isEqualTo(1)
        assertThat(refreshed.wallMs).isGreaterThan(fiveDaysAgo)
        assertThat(refreshed.sessionEnd).isEqualTo(session.endWall)

        // E infatti col riferimento fresco il confine successivo passa.
        assertThat(
            SkipAllowanceStore.startsNewSession(
                refreshed,
                nextSession,
                refreshed.wallMs + 86_400_000L,
                refreshed.elapsedMs + 86_400_000L,
            ),
        ).isTrue()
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

        val state = firstPolicy.skipAllowance!!
        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, state.session, state.allowance)).isTrue()
        assertThat(buildOverlay(2).second.skipAllowance?.remaining).isEqualTo(1)

        assertThat(SkipAllowanceStore.tryConsume(ctx, 42, state.session, state.allowance)).isTrue()
        val (exhausted, policy) = buildOverlay(2)
        assertThat(exhausted.allowBypassAfterCountdown).isFalse()
        assertThat(policy.skipAllowance?.remaining).isEqualTo(0)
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
