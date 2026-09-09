package com.dev.koru.service

import com.google.common.truth.Truth.assertThat
import org.junit.Test

/**
 * Tests for [resolveCountdownSeconds] — la durata del countdown dell'overlay.
 *
 * Il caso che conta e' l'ULTIMO: il pavimento globale non deve poter accorciare
 * la frizione progressiva. E' l'unico modo in cui questa feature puo' rendere
 * l'app piu' permissiva invece che meno.
 */
class OverlayCountdownPolicyTest {

    private val default = UiSettingsStore.DEFAULT_OVERLAY_COUNTDOWN_SECONDS

    @Test
    fun noOverrideAndDefaultFloor_usesConfigValue() {
        assertThat(
            resolveCountdownSeconds(
                configSeconds = 8,
                overrideSeconds = null,
                floorSeconds = default,
            ),
        ).isEqualTo(8)
    }

    @Test
    fun floorRaisesTheConfigValue() {
        assertThat(
            resolveCountdownSeconds(
                configSeconds = 8,
                overrideSeconds = null,
                floorSeconds = 30,
            ),
        ).isEqualTo(30)
    }

    @Test
    fun floorBelowConfigValue_leavesItAlone() {
        // Un config per-app piu' lungo del pavimento resta com'e': il
        // pavimento e' un minimo, non un valore assoluto.
        assertThat(
            resolveCountdownSeconds(
                configSeconds = 25,
                overrideSeconds = null,
                floorSeconds = 8,
            ),
        ).isEqualTo(25)
    }

    @Test
    fun overrideWins_overConfigValue() {
        // Frizione progressiva sui limiti: l'override sostituisce il config.
        assertThat(
            resolveCountdownSeconds(
                configSeconds = 8,
                overrideSeconds = 60,
                floorSeconds = default,
            ),
        ).isEqualTo(60)
    }

    @Test
    fun floorRaisesAnOverrideThatIsShorterThanIt() {
        // Pavimento a 45s, primo sforamento del giorno (override 15s):
        // l'utente ha chiesto almeno 45, li deve avere anche qui.
        assertThat(
            resolveCountdownSeconds(
                configSeconds = 8,
                overrideSeconds = 15,
                floorSeconds = 45,
            ),
        ).isEqualTo(45)
    }

    @Test
    fun floorNeverShortensTheProgressiveFriction() {
        // IL caso da non rompere: quarto sforamento (override 120s) con il
        // pavimento a 45s resta 120s. Se qui uscisse 45 l'impostazione
        // "piu' attrito" avrebbe TOLTO attrito.
        assertThat(
            resolveCountdownSeconds(
                configSeconds = 8,
                overrideSeconds = 120,
                floorSeconds = 45,
            ),
        ).isEqualTo(120)
    }

    @Test
    fun theWholeProgressiveLadderSurvivesTheDefaultFloor() {
        // Con il pavimento al default la scala 15→30→60→120 deve essere
        // identica a prima che la preferenza esistesse.
        val ladder = listOf(15, 30, 60, 120)
        val resolved = ladder.map {
            resolveCountdownSeconds(
                configSeconds = 8,
                overrideSeconds = it,
                floorSeconds = default,
            )
        }
        assertThat(resolved).isEqualTo(ladder)
    }
}
