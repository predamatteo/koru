package com.dev.koru.notification

import android.app.Notification
import android.content.Context
import android.os.SystemClock
import com.dev.koru.service.AllowlistScope
import com.dev.koru.service.BlockPolicyEvaluator
import com.dev.koru.service.ProfileSnapshotLoader
import com.dev.koru.service.ProfilesSnapshot
import com.dev.koru.service.currentWifiSsid
import java.util.Calendar

/**
 * "Silenzia le notifiche delle app bloccate": un profilo attivo ORA, con
 * l'opzione accesa, blocca l'app che ha notificato?
 *
 * Legge i profili per conto proprio invece di chiederli all'AccessibilityService:
 * il listener deve funzionare anche quando quello è spento.
 */
object ProfileNotificationGate {

    /// Oltre questo tempo i profili si rileggono dal DB. Una pausa o uno
    /// spegnimento appena fatti possono quindi tardare di qualche secondo.
    private const val CACHE_MS = 10_000L

    /// Mai silenziate, qualunque cosa dica il profilo.
    private val NEVER = setOf(
        Notification.CATEGORY_CALL,
        Notification.CATEGORY_ALARM,
        Notification.CATEGORY_REMINDER,
        Notification.CATEGORY_NAVIGATION,
    )

    private var snapshot = ProfilesSnapshot.EMPTY
    private var loadedAt = -CACHE_MS

    /// Legge il DB: da chiamare fuori dal main thread.
    @Synchronized
    fun shouldSilence(context: Context, pkg: String, category: String?): Boolean {
        val now = SystemClock.elapsedRealtime()
        if (now - loadedAt >= CACHE_MS) {
            snapshot = try {
                ProfileSnapshotLoader.load(context)
            } catch (_: Exception) {
                ProfilesSnapshot.EMPTY
            }
            loadedAt = now
        }
        val cal = Calendar.getInstance()
        return silences(
            snapshot = snapshot,
            pkg = pkg,
            category = category,
            nowWallMs = cal.timeInMillis,
            nowMinutesOfDay = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE),
            // Calendar: domenica=1 … sabato=7; DayFlags: lunedì=bit 0.
            todayDayFlag = 1 shl ((cal.get(Calendar.DAY_OF_WEEK) + 5) % 7),
            currentWifiSsid = if (snapshot.profileWifis.isEmpty()) null else currentWifiSsid(context),
            allowlistCanBlock = { AllowlistScope.canBlock(context, it) },
        )
    }

    internal fun silences(
        snapshot: ProfilesSnapshot,
        pkg: String,
        category: String?,
        nowWallMs: Long,
        nowMinutesOfDay: Int,
        todayDayFlag: Int,
        currentWifiSsid: String?,
        allowlistCanBlock: (String) -> Boolean,
    ): Boolean = category !in NEVER && snapshot.profiles.any { p ->
        p.blockNotifications &&
            BlockPolicyEvaluator.targetsApp(
                p, snapshot.profileApps[p.id].orEmpty(), pkg, allowlistCanBlock,
            ) &&
            BlockPolicyEvaluator.isProfileActiveNow(
                profile = p,
                intervals = snapshot.profileIntervals[p.id].orEmpty(),
                wifiSet = snapshot.profileWifis[p.id],
                nowWallMs = nowWallMs,
                nowMinutesOfDay = nowMinutesOfDay,
                todayDayFlag = todayDayFlag,
                currentWifiSsid = currentWifiSsid,
            )
    }
}
