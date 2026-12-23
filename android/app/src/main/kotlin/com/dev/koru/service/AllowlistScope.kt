package com.dev.koru.service

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.provider.AlarmClock
import android.telecom.TelecomManager
import android.view.inputmethod.InputMethodManager
import com.dev.koru.contract.BlockingContract
import com.dev.koru.db.NativeAppRelation
import com.dev.koru.db.NativeProfile
import java.util.concurrent.ConcurrentHashMap

/**
 * Cosa può bloccare un profilo "solo queste app".
 *
 * Una blocklist blocca ciò che l'utente ha scelto; un'allowlist blocca TUTTO IL
 * RESTO, e nel resto ci sono la chiamata in arrivo, la sveglia che suona, la
 * tastiera, le finestre di sistema. Qui sta il confine: si blocca solo un'app
 * apribile dal drawer che non sia un launcher né un servizio essenziale.
 *
 * Le Impostazioni sono fra gli essenziali di proposito: chiuderle è compito
 * dello strict mode, non di un profilo.
 */
object AllowlistScope {

    private val cache = ConcurrentHashMap<String, Boolean>()

    /// Azzerata a ogni ricarica forzata dei profili: basta a seguire un cambio
    /// di telefono/tastiera predefiniti senza interrogare il sistema a ogni evento.
    fun invalidate() = cache.clear()

    fun canBlock(context: Context, pkg: String): Boolean = cache.getOrPut(pkg) {
        val app = context.applicationContext
        canBlock(
            pkg = pkg,
            selfPackage = app.packageName,
            skipPackages = KoruAccessibilityService.SKIP_PACKAGES,
            essentials = essentials(app),
            isLaunchable = app.packageManager.getLaunchIntentForPackage(pkg) != null,
            isLauncher = isLauncher(app, pkg),
        )
    }

    /// La regola, pura.
    internal fun canBlock(
        pkg: String,
        selfPackage: String,
        skipPackages: Set<String>,
        essentials: Set<String>,
        isLaunchable: Boolean,
        isLauncher: Boolean,
    ): Boolean = isLaunchable && !isLauncher &&
        pkg != selfPackage && pkg !in skipPackages && pkg !in essentials

    /// Un profilo acceso in allowlist con almeno un'app richiede di osservare
    /// OGNI app: quelle da bloccare sono proprio quelle che nessuna lista nomina.
    fun needsWatchAll(
        profiles: List<NativeProfile>,
        profileApps: Map<Int, List<NativeAppRelation>>,
    ): Boolean = profiles.any { p ->
        p.isEnabled && p.blockingMode == BlockPolicyEvaluator.MODE_ALLOWLIST &&
            profileApps[p.id].orEmpty().any { it.isEnabled }
    }

    private fun isLauncher(context: Context, pkg: String): Boolean = try {
        context.packageManager.queryIntentActivities(
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME).setPackage(pkg),
            0,
        ).isNotEmpty()
    } catch (_: Exception) {
        false
    }

    private fun essentials(context: Context): Set<String> = buildSet {
        addAll(BlockingContract.SETTINGS_PACKAGES)
        runCatching { context.getSystemService(TelecomManager::class.java)?.defaultDialerPackage }
            .getOrNull()?.let(::add)
        runCatching { context.getSystemService(TelecomManager::class.java)?.systemDialerPackage }
            .getOrNull()?.let(::add)
        runCatching {
            context.getSystemService(InputMethodManager::class.java)
                ?.enabledInputMethodList?.map { it.packageName }
        }.getOrNull()?.let(::addAll)
        runCatching {
            context.packageManager.queryIntentActivities(
                Intent(AlarmClock.ACTION_SHOW_ALARMS), PackageManager.MATCH_DEFAULT_ONLY,
            ).map { it.activityInfo.packageName }
        }.getOrNull()?.let(::addAll)
    }
}
