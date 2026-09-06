package com.dev.koru.service

import android.content.Context
import com.dev.koru.db.NativeInterval
import com.dev.koru.db.NativeProfile
import com.dev.koru.overlay.OverlayConfig
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * Quanti "Apri comunque" concede un profilo, e per quanto valgono.
 *
 * ## Il modello
 * `profiles.skip_allowance` dice quanti skip il profilo regala **per sessione
 * di blocco**; [SkipAllowanceStore] tiene il conto di quelli spesi. Tre valori:
 *
 *  - `-1` illimitati → è il default e il comportamento storico: il countdown
 *    dell'overlay porta al duration picker quante volte si vuole;
 *  - `0` nessuno → l'overlay non mostra affatto il countdown, mostra il
 *    lucchetto. È la stessa forma del cap giornaliero strict, ed è il "blocco
 *    permanente" richiesto: finché il profilo è attivo non si passa;
 *  - `N > 0` → i primi N blocchi della sessione sono skippabili, dal
 *    successivo l'overlay diventa quello del caso `0` fino alla sessione dopo.
 *
 * L'allowance è **per profilo, non per app**: è un budget condiviso da tutto
 * ciò che quel profilo blocca (app, sezioni in-app, siti). Spenderlo su
 * Instagram lo toglie a YouTube — che è il punto: il tetto misura quante volte
 * cedi, non quante app hai.
 *
 * ## Che cos'è una "sessione"
 * La finestra di attivazione corrente del profilo, identificata da
 * [sessionToken]. Un profilo con fascia 20:00–23:00 concede il suo budget
 * ogni sera; se attraversa la mezzanotte, la sessione è quella iniziata
 * ieri, non due mezze sessioni. Un profilo **senza** vincolo orario (nessuna
 * fascia, oppure fascia 24h, oppure niente `PROFILE_TYPE_TIME`) non ha un
 * confine naturale: lì la sessione è il giorno, altrimenti il primo esaurirsi
 * del budget sarebbe definitivo per sempre.
 *
 * Il token NON incorpora wifi né `onUntil`: un profilo legato a un SSID
 * riparte comunque a ogni giorno/finestra. Entrare e uscire dalla rete non
 * ricarica il budget — sarebbe un reset a comando.
 *
 * ## Cosa NON è gateato
 * Solo la direzione che indebolisce. Alzare l'allowance (o passare a
 * illimitati) è un cambio "più permissivo" e in UI passa dalla sfida di
 * sblocco; abbassarlo è gratis. Vedi `profile_editor_screen.dart`.
 */
object SkipAllowancePolicy {

    /// Bit `PROFILE_TYPE_TIME` (mirror di [BlockPolicyEvaluator] e del lato Dart).
    private const val PROFILE_TYPE_TIME = 1

    /// Valore di `skip_allowance` che significa "nessun tetto".
    const val UNLIMITED = -1

    private val dayFormat: SimpleDateFormat
        get() = SimpleDateFormat("yyyy-MM-dd", Locale.US)

    /**
     * Identificatore della sessione di blocco corrente del profilo. PURA:
     * clock e date sono iniettati, così è testabile senza Android e senza
     * dipendere dal giorno in cui gira la suite.
     *
     * Forme possibili (il prefisso serve solo a rendere i token leggibili nei
     * log e impossibili da confondere fra loro):
     *  - `d:<data>` — sessione giornaliera (nessuna finestra oraria valida);
     *  - `w:<data-di-inizio>:<minuto-di-inizio>` — sessione legata alla
     *    finestra in cui cadiamo ORA. La data è quella in cui la finestra è
     *    COMINCIATA: per una 22:00→06:00 attraversata all'una di notte è ieri.
     *
     * @param todayDate data odierna `yyyy-MM-dd` (wall clock).
     * @param previousDate il giorno prima di [todayDate], stessa forma.
     */
    fun sessionToken(
        profile: NativeProfile,
        intervals: List<NativeInterval>,
        todayDate: String,
        previousDate: String,
        nowMinutesOfDay: Int,
    ): String {
        val hasTimeType = (profile.typeCombinations and PROFILE_TYPE_TIME) != 0
        if (!hasTimeType || intervals.isEmpty()) return "d:$todayDate"
        // Ordine deterministico: fasce sovrapposte non devono produrre un
        // token diverso a seconda di come il DB le ha restituite, altrimenti
        // il contatore si azzererebbe a ogni riordino.
        val match = intervals
            .sortedWith(compareBy({ it.fromMinutes }, { it.toMinutes }))
            .firstOrNull { iv ->
                // La fascia 24h (from == to) è "sempre dentro" ma non ha un
                // inizio significativo: la trattiamo come assenza di finestra.
                iv.fromMinutes != iv.toMinutes &&
                    BlockPolicyEvaluator.isNowInInterval(
                        nowMinutesOfDay,
                        iv.fromMinutes,
                        iv.toMinutes,
                    )
            } ?: return "d:$todayDate"
        // Cross-midnight e siamo nella coda dopo mezzanotte ⇒ la sessione è
        // cominciata IERI. Senza questo, la stessa notte varrebbe due budget.
        val startedYesterday = match.fromMinutes > match.toMinutes &&
            nowMinutesOfDay < match.toMinutes
        val startDate = if (startedYesterday) previousDate else todayDate
        return "w:$startDate:${match.fromMinutes}"
    }

    /// Comodità per i chiamanti di produzione: le due date che [sessionToken]
    /// si aspetta, dal [Calendar] già costruito dal path di blocco.
    fun dayStamps(cal: Calendar): Pair<String, String> {
        val fmt = dayFormat
        val today = fmt.format(Date(cal.timeInMillis))
        val prev = fmt.format(Date(cal.timeInMillis - 24L * 3_600_000L))
        return today to prev
    }

    /**
     * Stato dell'allowance per il blocco che stiamo per mostrare. `null`
     * quando il profilo non ha tetto (`skipAllowance < 0`): l'overlay si
     * comporta esattamente come prima di questa feature.
     */
    fun stateFor(
        context: Context,
        profile: NativeProfile,
        intervals: List<NativeInterval>,
        cal: Calendar = Calendar.getInstance(),
    ): SkipAllowanceState? {
        if (profile.skipAllowance < 0) return null
        val (today, previous) = dayStamps(cal)
        val token = sessionToken(
            profile = profile,
            intervals = intervals,
            todayDate = today,
            previousDate = previous,
            nowMinutesOfDay = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE),
        )
        // Allowance 0: nessuno skip da contare, e soprattutto nessuna lettura
        // del file sul path caldo del blocco.
        val used = if (profile.skipAllowance == 0) {
            0
        } else {
            SkipAllowanceStore.usedFor(context, profile.id, token)
        }
        return SkipAllowanceState(
            profileId = profile.id,
            sessionToken = token,
            allowance = profile.skipAllowance,
            used = used,
        )
    }

    /**
     * (config, policy) per un blocco di PROFILO (app / sezione / sito),
     * gemello di [OverlayPolicies.buildUsageLimitOverlay] per i cap.
     *
     * Vive qui e non nei due service perché il path primario
     * ([KoruAccessibilityService]) e il backup ([LockForegroundService]) devono
     * mostrare lo STESSO overlay: se divergono, l'utente vede il blocco
     * indurirsi o ammorbidirsi a seconda che l'AccessibilityService sia vivo,
     * che è esattamente il tipo di deriva che questo codebase paga più caro.
     */
    fun buildProfileBlockOverlay(
        context: Context,
        profile: NativeProfile,
        intervals: List<NativeInterval>,
        baseConfig: OverlayConfig = OverlayConfig.DEFAULT,
        cal: Calendar = Calendar.getInstance(),
    ): Pair<OverlayConfig, BypassPolicy> {
        val state = stateFor(context, profile, intervals, cal)
            ?: return baseConfig to BypassPolicy()
        if (state.exhausted) {
            // Niente "Open anyway": l'overlay renderizza il lucchetto. Il flag
            // sovrascrive l'eventuale `allowBypassAfterCountdown` della config
            // per-app, per la stessa ragione per cui lo strict lo sovrascrive
            // sul cap: la regola del profilo vince sul branding della relation.
            return baseConfig.copy(allowBypassAfterCountdown = false) to
                BypassPolicy(skipAllowance = state)
        }
        return baseConfig to BypassPolicy(skipAllowance = state)
    }

    /**
     * Registra lo skip appena concesso. Chiamata da
     * [OverlayManager.handleBypassChosen], cioè dall'UNICO punto in cui un
     * bypass viene realmente accordato: metterla nei due `onBypassOpen` dei
     * service l'avrebbe duplicata e resa scavalcabile dal path che qualcuno si
     * dimentica di aggiornare.
     */
    fun consume(context: Context, state: SkipAllowanceState) {
        if (state.unlimited) return
        SkipAllowanceStore.consume(context, state.profileId, state.sessionToken)
    }
}

/**
 * Fotografia dell'allowance di un profilo al momento di un blocco.
 *
 * @property allowance il tetto letto dal DB (0 = nessuno skip; >0 il massimo).
 *   Il caso "illimitati" non arriva mai qui: [SkipAllowancePolicy.stateFor]
 *   ritorna `null`, così il chiamante distingue "nessun tetto" da "tetto
 *   esaurito" senza doverlo dedurre da un numero.
 * @property used skip già spesi nella sessione [sessionToken].
 */
data class SkipAllowanceState(
    val profileId: Int,
    val sessionToken: String,
    val allowance: Int,
    val used: Int,
) {
    val unlimited: Boolean get() = allowance < 0

    /// Skip ancora disponibili in questa sessione (mai negativo).
    val remaining: Int get() = (allowance - used).coerceAtLeast(0)

    /// Il profilo non concede (più) skip: overlay col lucchetto.
    val exhausted: Boolean get() = !unlimited && remaining <= 0
}
