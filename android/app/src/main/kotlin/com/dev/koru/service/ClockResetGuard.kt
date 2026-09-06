package com.dev.koru.service

import kotlin.math.abs

/**
 * Guardia monotonica condivisa: "il tempo trascorso fra due istanti è
 * CREDIBILE?".
 *
 * Serve a ogni contatore che si azzera al passare del tempo — la frizione
 * progressiva del cap giornaliero ([BypassCountStore.decideDay]) e gli skip
 * concessi per sessione ([SkipAllowancePolicy]). Sono entrambi limiti che
 * l'utente si è imposto da sé, quindi l'avversario del modello di minaccia è
 * l'utente stesso: spostare la data in avanti (o indietro, o attraverso un
 * reboot) per "guadagnare" un contatore fresco è l'attacco.
 *
 * L'invariante è **fail-secure**: in caso di ambiguità NON si concede il
 * reset. Un reset negato significa più frizione (contatore ancora pieno), mai
 * meno — l'unico costo di un falso negativo è qualche skip in meno per un
 * utente che ha davvero spento il telefono per giorni.
 *
 * ## Perché è un oggetto a parte
 * Questa decisione viveva inline in [BypassCountStore.decideDay] (SEC-05).
 * Riscriverla una seconda volta per gli skip avrebbe creato due copie della
 * stessa regola di sicurezza, destinate a divergere in silenzio — la stessa
 * trappola che il contratto di schema cross-runtime ci costa già. Qui la
 * regola è UNA: [BypassCountStore.decideDay] la chiama, e la chiama
 * [SkipAllowancePolicy].
 *
 * Non è un refactor di comportamento: le quattro branch originali di
 * `decideDay` collassano esattamente in questa funzione (i due casi
 * "wall indietro" e "wall in avanti incoerente" sono già sottoinsiemi di
 * `|wallDelta - elapsedDelta| > tolleranza`, dato che `elapsedDelta >= 0`
 * quando non c'è stato reboot).
 */
object ClockResetGuard {

    /// Tolleranza fra delta wall e delta monotonico. Oltre questa differenza
    /// assumiamo manipolazione dell'orologio. 1 minuto + 1 ora di slack copre
    /// NTP / DST / cambio timezone legittimi.
    const val TIME_DRIFT_TOLERANCE_MS = 60_000L + 3_600_000L

    /// Tempo "spento" plausibile per un reboot. Attraverso un reboot il clock
    /// monotonico riparte da zero e non è più un riferimento, quindi l'unico
    /// criterio rimasto è che l'avanzamento del wall clock sia compatibile con
    /// un device spento: fino a 48h (copre un weekend). Oltre, o negativo, è
    /// l'attacco → niente reset.
    const val MAX_PLAUSIBLE_OFF_MS = 2L * 24 * 3_600_000L

    /**
     * Il tempo passato fra la baseline (`lastWall`, `lastElapsed`) e adesso è
     * abbastanza credibile da autorizzare l'azzeramento di un contatore?
     *
     * PURA: nessun clock di sistema letto qui dentro: i quattro istanti sono
     * iniettati dal chiamante, che è anche il solo a sapere dove sta la sua
     * baseline.
     *
     * @param lastWall `System.currentTimeMillis()` all'ultima baseline.
     * @param lastElapsed `SystemClock.elapsedRealtime()` alla stessa baseline.
     */
    fun allowsReset(
        lastWall: Long,
        lastElapsed: Long,
        nowWall: Long,
        nowElapsed: Long,
    ): Boolean {
        val wallDelta = nowWall - lastWall
        val elapsedDelta = nowElapsed - lastElapsed
        // elapsedRealtime regredito ⇒ reboot: il monotonico non copre
        // l'intervallo, resta solo la plausibilità del salto wall.
        if (elapsedDelta < 0L) return wallDelta in 0..MAX_PLAUSIBLE_OFF_MS
        // Stesso boot: i due orologi devono aver camminato insieme. Copre sia
        // il salto all'indietro (wallDelta negativo) sia quello in avanti.
        return abs(wallDelta - elapsedDelta) <= TIME_DRIFT_TOLERANCE_MS
    }
}
