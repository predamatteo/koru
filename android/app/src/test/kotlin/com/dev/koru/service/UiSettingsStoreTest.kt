package com.dev.koru.service

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import com.google.common.truth.Truth.assertThat
import java.io.File
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * Tests for [UiSettingsStore] — lo store cross-process del font scelto in-app.
 *
 * Verifica il round-trip write→read, l'overwrite, la persistenza attraverso un
 * reset di cache (simula il processo `:accessibility` con cache fredda) e il
 * fallback fail-safe a System su file corrotto/assente. Stesso pattern di
 * [BypassCountStoreTest] (ARCH-03): cache di processo azzerata via test hook.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class UiSettingsStoreTest {

    private val fileName = "koru_ui_settings.json"

    @Before
    fun setUp() {
        clearFileAndCache()
    }

    @After
    fun tearDown() {
        clearFileAndCache()
    }

    private fun clearFileAndCache() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        File(ctx.filesDir, fileName).delete()
        File(ctx.filesDir, "$fileName.tmp").delete()
        File(ctx.filesDir, "$fileName.lock").delete()
        UiSettingsStore.invalidateCacheForTest()
    }

    @Test
    fun activeFontId_emptyFile_returnsSystemDefault() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        assertThat(UiSettingsStore.DEFAULT_FONT_ID).isEqualTo(0)
        assertThat(UiSettingsStore.activeFontId(ctx))
            .isEqualTo(UiSettingsStore.DEFAULT_FONT_ID)
    }

    @Test
    fun setActiveFontId_thenRead_roundTrips() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        assertThat(UiSettingsStore.setActiveFontId(ctx, 2)).isTrue()
        assertThat(UiSettingsStore.activeFontId(ctx)).isEqualTo(2)
    }

    @Test
    fun setActiveFontId_overwritesPreviousValue() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        UiSettingsStore.setActiveFontId(ctx, 1)
        UiSettingsStore.setActiveFontId(ctx, 4)
        assertThat(UiSettingsStore.activeFontId(ctx)).isEqualTo(4)
    }

    @Test
    fun activeFontId_persistsAcrossCacheReset() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        UiSettingsStore.setActiveFontId(ctx, 3)
        // Simula un secondo processo (es. :accessibility) con cache fredda:
        // il valore deve essere riletto dal file su disco.
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.activeFontId(ctx)).isEqualTo(3)
    }

    @Test
    fun activeFontId_corruptedFile_returnsSystemDefault() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        File(ctx.filesDir, fileName).writeText("{not json")
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.activeFontId(ctx))
            .isEqualTo(UiSettingsStore.DEFAULT_FONT_ID)
    }

    @Test
    fun legacyFileWithTheRetiredReelKey_stillReadsTheFont() {
        // File scritto quando il contatore di reel aveva ancora un
        // interruttore: la chiave `reelCounterEnabled` c'e' ma nessuno la
        // legge piu'. Non deve far fallire il parsing del resto.
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        File(ctx.filesDir, fileName)
            .writeText("""{"activeFontId":3,"reelCounterEnabled":false}""")
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.activeFontId(ctx)).isEqualTo(3)
    }

    // ---------------- overlay countdown ----------------

    @Test
    fun overlayCountdownSeconds_emptyFile_returnsDefault() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        assertThat(UiSettingsStore.DEFAULT_OVERLAY_COUNTDOWN_SECONDS).isEqualTo(8)
        assertThat(UiSettingsStore.overlayCountdownSeconds(ctx))
            .isEqualTo(UiSettingsStore.DEFAULT_OVERLAY_COUNTDOWN_SECONDS)
    }

    @Test
    fun setOverlayCountdownSeconds_thenRead_roundTrips() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        assertThat(UiSettingsStore.setOverlayCountdownSeconds(ctx, 30)).isTrue()
        assertThat(UiSettingsStore.overlayCountdownSeconds(ctx)).isEqualTo(30)
    }

    @Test
    fun setOverlayCountdownSeconds_belowMinimum_isClampedUp() {
        // La UI non offre valori sotto il minimo, ma il clamp deve vivere qui:
        // questo store e' cio' che l'enforcement legge davvero, e nessun
        // caller (channel malformato incluso) puo' portare la frizione sotto
        // la soglia.
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        UiSettingsStore.setOverlayCountdownSeconds(ctx, 1)
        assertThat(UiSettingsStore.overlayCountdownSeconds(ctx))
            .isEqualTo(UiSettingsStore.MIN_OVERLAY_COUNTDOWN_SECONDS)
    }

    @Test
    fun overlayCountdownSeconds_fileWithBelowMinimumValue_isClampedOnRead() {
        // Difesa sul path di lettura: un file scritto a mano / da un restore
        // con un valore fuori scala non deve accorciare il countdown.
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        File(ctx.filesDir, fileName)
            .writeText("""{"activeFontId":0,"overlayCountdownSeconds":2}""")
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.overlayCountdownSeconds(ctx))
            .isEqualTo(UiSettingsStore.MIN_OVERLAY_COUNTDOWN_SECONDS)
    }

    @Test
    fun overlayCountdownSeconds_persistsAcrossCacheReset() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        UiSettingsStore.setOverlayCountdownSeconds(ctx, 45)
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.overlayCountdownSeconds(ctx)).isEqualTo(45)
    }

    @Test
    fun overlayCountdownSeconds_corruptedFile_returnsDefault() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        File(ctx.filesDir, fileName).writeText("{not json")
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.overlayCountdownSeconds(ctx))
            .isEqualTo(UiSettingsStore.DEFAULT_OVERLAY_COUNTDOWN_SECONDS)
    }

    @Test
    fun legacyFileWithoutTheCountdownKey_returnsDefaultNotZero() {
        // File scritto da una build precedente a questa preferenza: la chiave
        // manca. `optInt` senza default esplicito darebbe 0 — cioe' nessun
        // countdown, l'overlay diventerebbe un pulsante.
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        File(ctx.filesDir, fileName).writeText("""{"activeFontId":2}""")
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.overlayCountdownSeconds(ctx))
            .isEqualTo(UiSettingsStore.DEFAULT_OVERLAY_COUNTDOWN_SECONDS)
    }

    @Test
    fun theTwoPreferencesDoNotClobberEachOther() {
        // Legge-modifica-scrive: scrivere il countdown non deve azzerare il
        // font (e viceversa). Vivono nello stesso file JSON.
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        UiSettingsStore.setActiveFontId(ctx, 4)
        UiSettingsStore.setOverlayCountdownSeconds(ctx, 20)
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.activeFontId(ctx)).isEqualTo(4)
        assertThat(UiSettingsStore.overlayCountdownSeconds(ctx)).isEqualTo(20)
    }

    @Test
    fun dailyReelLimit_defaultsToNone_andDoesNotDisturbTheOthers() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        assertThat(UiSettingsStore.dailyReelLimit(ctx)).isEqualTo(0)
        UiSettingsStore.setActiveFontId(ctx, 2)
        assertThat(UiSettingsStore.setDailyReelLimit(ctx, 50)).isTrue()
        UiSettingsStore.invalidateCacheForTest()
        assertThat(UiSettingsStore.dailyReelLimit(ctx)).isEqualTo(50)
        assertThat(UiSettingsStore.activeFontId(ctx)).isEqualTo(2)
        UiSettingsStore.setDailyReelLimit(ctx, -3)
        assertThat(UiSettingsStore.dailyReelLimit(ctx)).isEqualTo(0)
    }
}
