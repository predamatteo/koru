package com.dev.koru.service

import com.dev.koru.db.NativeAppRelation
import com.dev.koru.db.NativeProfile
import com.google.common.truth.Truth.assertThat
import org.junit.Test

class AllowlistScopeTest {

    private fun canBlock(
        pkg: String = "com.game",
        isLaunchable: Boolean = true,
        isLauncher: Boolean = false,
    ) = AllowlistScope.canBlock(
        pkg = pkg,
        selfPackage = "com.dev.koru",
        skipPackages = setOf("com.android.systemui"),
        essentials = setOf("com.dialer", "com.android.settings", "com.keyboard"),
        isLaunchable = isLaunchable,
        isLauncher = isLauncher,
    )

    private fun profile(mode: Int, enabled: Boolean = true) = NativeProfile(
        id = 1, title = "", typeCombinations = 0, onConditions = 0, operator = 0,
        dayFlags = 127, blockNotifications = false, blockLaunch = false,
        isEnabled = enabled, isLocked = false, onUntil = 0L, lockedUntil = 0L,
        pausedUntil = 0L, blockingMode = mode, blockUnsupportedBrowsers = false,
        blockAdultContent = false, colorHex = "", emoji = "",
    )

    private fun apps(enabled: Boolean) =
        mapOf(1 to listOf(NativeAppRelation("com.ok", 1, enabled, null, null)))

    @Test
    fun ordinaryAppIsBlockable() = assertThat(canBlock()).isTrue()

    @Test
    fun essentialsAreNeverBlocked() {
        for (p in listOf("com.dialer", "com.android.settings", "com.keyboard", "com.dev.koru",
            "com.android.systemui")) assertThat(canBlock(p)).isFalse()
    }

    @Test
    fun systemWindowsAndLaunchersAreNeverBlocked() {
        // Dialog dei permessi, installer, UI di chiamata: nessuna icona nel drawer.
        assertThat(canBlock(isLaunchable = false)).isFalse()
        assertThat(canBlock(isLauncher = true)).isFalse()
    }

    @Test
    fun watchAllOnlyForAnEnabledNonEmptyAllowlist() {
        assertThat(AllowlistScope.needsWatchAll(listOf(profile(1)), apps(true))).isTrue()
        assertThat(AllowlistScope.needsWatchAll(listOf(profile(1)), apps(false))).isFalse()
        assertThat(AllowlistScope.needsWatchAll(listOf(profile(1)), emptyMap())).isFalse()
        assertThat(AllowlistScope.needsWatchAll(listOf(profile(0)), apps(true))).isFalse()
        assertThat(AllowlistScope.needsWatchAll(listOf(profile(1, false)), apps(true))).isFalse()
    }
}
