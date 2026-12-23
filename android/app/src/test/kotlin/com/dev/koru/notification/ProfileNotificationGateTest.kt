package com.dev.koru.notification

import android.app.Notification
import com.dev.koru.db.NativeAppRelation
import com.dev.koru.db.NativeProfile
import com.dev.koru.service.ProfilesSnapshot
import com.google.common.truth.Truth.assertThat
import org.junit.Test

class ProfileNotificationGateTest {

    private fun profile(mute: Boolean = true, pausedUntil: Long = 0L, days: Int = 1) =
        NativeProfile(
            id = 1, title = "", typeCombinations = 0, onConditions = 0, operator = 0,
            dayFlags = days, blockNotifications = mute, blockLaunch = false,
            isEnabled = true, isLocked = false, onUntil = 0L, lockedUntil = 0L,
            pausedUntil = pausedUntil, blockingMode = 0, blockUnsupportedBrowsers = false,
            blockAdultContent = false, colorHex = "", emoji = "",
        )

    private fun silences(p: NativeProfile, pkg: String = "com.ig", category: String? = null) =
        ProfileNotificationGate.silences(
            snapshot = ProfilesSnapshot.EMPTY.copy(
                profiles = listOf(p),
                profileApps = mapOf(
                    1 to listOf(NativeAppRelation("com.ig", 1, true, null, null)),
                ),
            ),
            pkg = pkg,
            category = category,
            nowWallMs = 1_000L,
            nowMinutesOfDay = 600,
            todayDayFlag = 1,
            currentWifiSsid = null,
            allowlistCanBlock = { true },
        )

    @Test
    fun onlyBlockedAppsOfAnActiveMutingProfile() {
        assertThat(silences(profile())).isTrue()
        assertThat(silences(profile(), pkg = "com.mail")).isFalse()
        assertThat(silences(profile(mute = false))).isFalse()
        assertThat(silences(profile(pausedUntil = 2_000L))).isFalse()
        assertThat(silences(profile(days = 2))).isFalse()
    }

    @Test
    fun callsAlarmsAndNavigationAlwaysGetThrough() {
        assertThat(silences(profile(), category = Notification.CATEGORY_CALL)).isFalse()
        assertThat(silences(profile(), category = Notification.CATEGORY_ALARM)).isFalse()
        assertThat(silences(profile(), category = Notification.CATEGORY_MESSAGE)).isTrue()
    }
}
