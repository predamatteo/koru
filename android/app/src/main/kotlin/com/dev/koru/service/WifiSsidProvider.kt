package com.dev.koru.service

import android.content.Context
import android.net.wifi.SupplicantState
import android.net.wifi.WifiManager

/** Sappiamo con certezza di NON essere connessi a una rete WiFi. */
const val NOT_ON_WIFI = ""

/**
 * SSID WiFi corrente: UNICO punto di lettura, usato dai due path di enforcement
 * ([KoruAccessibilityService], [LockRunnable]) e dalla UI (`WifiCallHandler`).
 *
 * Tre esiti distinti, perché confonderli spegneva il blocco in silenzio:
 *  - il nome della rete;
 *  - [NOT_ON_WIFI] se il WiFi è spento o non connesso;
 *  - `null` se siamo connessi (o non lo sappiamo) ma il nome è ILLEGGIBILE:
 *    manca ACCESS_FINE_LOCATION o la posizione è spenta. L'evaluator in questo
 *    caso ignora il vincolo e tiene il profilo attivo (fail-secure).
 */
@Suppress("DEPRECATION")
fun currentWifiSsid(context: Context): String? = try {
    val wm = context.applicationContext
        .getSystemService(Context.WIFI_SERVICE) as? WifiManager
    val info = wm?.connectionInfo
    when {
        wm == null -> null
        !wm.isWifiEnabled -> NOT_ON_WIFI
        info == null -> null
        else -> normalizeSsid(info.ssid, info.supplicantState == SupplicantState.COMPLETED)
    }
} catch (_: Exception) {
    null
}

/** Parte pura di [currentWifiSsid]: placeholder di sistema e virgolette. */
internal fun normalizeSsid(raw: String?, connected: Boolean): String? = when {
    !connected -> NOT_ON_WIFI
    raw.isNullOrEmpty() || raw == "<unknown ssid>" -> null
    // Il SSID arriva quotato (`"MyWifi"`), nel DB è salvato senza virgolette.
    raw.length >= 2 && raw.startsWith("\"") && raw.endsWith("\"") ->
        raw.substring(1, raw.length - 1)
    else -> raw
}
