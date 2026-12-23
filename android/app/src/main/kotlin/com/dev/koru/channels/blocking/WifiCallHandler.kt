package com.dev.koru.channels.blocking

import android.app.Activity
import com.dev.koru.service.currentWifiSsid
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Concern: lettura dell'SSID WiFi corrente (usato dai profili WiFi-scoped).
 * Stessa lettura dell'enforcement: `""` = non connessi, `null` = illeggibile.
 */
internal object WifiCallHandler : BlockingCallHandler {

    override val methods = setOf("getCurrentWifiSsid")

    override fun handle(call: MethodCall, result: MethodChannel.Result, activity: Activity) {
        result.success(currentWifiSsid(activity))
    }
}
