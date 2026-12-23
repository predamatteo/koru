package com.dev.koru.service

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import com.dev.koru.browser.BrowserConfigLoader
import com.dev.koru.db.NativeAppRelation
import com.dev.koru.db.NativeProfile
import com.dev.koru.db.NativeWebsiteRule

/**
 * Le regole "a interruttore" di un profilo, tradotte in regole ordinarie al
 * momento del caricamento: i siti per adulti diventano regole sito, i browser
 * non supportati diventano app bloccate.
 *
 * Tradurle QUI, invece di aggiungere rami all'evaluator, fa sì che valgano da
 * subito per tutto il resto — watched-set, confini orari, skip, overlay — senza
 * che nessuno di quei pezzi sappia che esistono.
 */
object ProfileExtraRules {

    /// Domini molto visitati + radici inequivocabili. Non è un filtro completo
    /// e non pretende di esserlo: copre l'impulso, non chi cerca un aggiramento.
    private val ADULT_DOMAINS = listOf(
        "beeg.com", "bongacams.com", "brazzers.com", "cam4.com", "camsoda.com",
        "chaturbate.com", "e621.net", "eporner.com", "erome.com", "fansly.com",
        "faphouse.com", "gelbooru.com", "hqporner.com", "livejasmin.com",
        "motherless.com", "myfreecams.com", "nhentai.net", "onlyfans.com",
        "redgifs.com", "redtube.com", "rule34.xxx", "spankbang.com",
        "stripchat.com", "thisvid.com", "tnaflix.com", "tube8.com", "txxx.com",
        "xhamster.com", "xnxx.com", "xvideos.com", "youjizz.com",
    )
    private val ADULT_KEYWORDS = listOf("porn", "hentai", "xvideos", "xhamster", "xnxx")

    private const val SYNTHETIC_ID = -1

    fun websiteRules(
        profiles: List<NativeProfile>,
        rules: Map<Int, List<NativeWebsiteRule>>,
    ): Map<Int, List<NativeWebsiteRule>> {
        val adult = profiles.filter { it.blockAdultContent }
        if (adult.isEmpty()) return rules
        // Le regole dell'utente restano davanti: se una combacia, è col SUO nome
        // che il blocco si presenta.
        return rules + adult.associate { it.id to rules[it.id].orEmpty() + adultRules(it.id) }
    }

    private fun adultRules(profileId: Int) =
        ADULT_DOMAINS.map { NativeWebsiteRule(SYNTHETIC_ID, profileId, it, 0, false, true) } +
            ADULT_KEYWORDS.map { NativeWebsiteRule(SYNTHETIC_ID, profileId, it, 1, false, true) }

    /// In allowlist non si tocca nulla: lì una riga accesa vuol dire "permessa",
    /// e un browser non in elenco è già bloccato.
    fun appRelations(
        profile: NativeProfile,
        relations: List<NativeAppRelation>,
        unsupportedBrowsers: () -> Set<String>,
    ): List<NativeAppRelation> {
        if (!profile.blockUnsupportedBrowsers ||
            profile.blockingMode != BlockPolicyEvaluator.MODE_BLOCKLIST
        ) return relations
        val already = relations.filter { it.isEnabled }.mapTo(HashSet()) { it.packageName }
        return relations + (unsupportedBrowsers() - already)
            .map { NativeAppRelation(it, profile.id, true, null, null) }
    }

    /// I browser installati di cui Koru non sa leggere la barra degli indirizzi.
    /// Chi dichiara di aprire QUALSIASI https è un browser; le app con i soli
    /// propri link (YouTube, Reddit…) non rispondono a questo dominio.
    fun unsupportedBrowsers(context: Context): Set<String> = try {
        context.packageManager.queryIntentActivities(
            Intent(Intent.ACTION_VIEW, Uri.parse("https://example.com"))
                .addCategory(Intent.CATEGORY_BROWSABLE),
            PackageManager.MATCH_ALL,
        ).map { it.activityInfo.packageName }
            .filterNot { it == context.packageName || BrowserConfigLoader.isBrowser(context, it) }
            .toSet()
    } catch (_: Exception) {
        emptySet()
    }
}
