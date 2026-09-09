package com.dev.koru.service

// -----------------------------------------------------------------------------
// Decisione pura "quanti secondi dura il countdown di QUESTO blocco?".
//
// Vive fuori da OverlayView.kt (che è Compose puro) per essere esercitabile da
// un unit test JVM senza far girare una composizione — stesso motivo di
// [shouldDismissOnSwipeUp].
// -----------------------------------------------------------------------------

/// Risolve i tre valori che concorrono alla durata del countdown dell'overlay.
///
/// 1. [configSeconds] — il countdown dell'[com.dev.koru.overlay.OverlayConfig]
///    per-app-per-profilo (default 8s).
/// 2. [overrideSeconds] — l'override della frizione progressiva sui limiti
///    giornalieri, `null` fuori da quel ramo. Quando c'è **sostituisce** il
///    valore di config: è già una scelta deliberata di quanto attrito mettere
///    a questo tentativo (15→30→60→120s a seconda dei bypass di oggi).
/// 3. [floorSeconds] — la preferenza globale dell'utente (Impostazioni ›
///    Disciplina › Timer dell'overlay), propagata al processo di enforcement
///    da [UiSettingsStore].
///
/// Il pavimento si applica **per ultimo e solo verso l'alto**. È l'invariante
/// che tiene in piedi la feature: se sostituisse il valore risolto invece di
/// fargli da minimo, alzare la preferenza a 45s accorcerebbe da 120s a 45s la
/// frizione del quarto sforamento — cioè l'utente otterrebbe MENO attrito
/// spostando lo slider verso più attrito.
internal fun resolveCountdownSeconds(
    configSeconds: Int,
    overrideSeconds: Int?,
    floorSeconds: Int,
): Int = (overrideSeconds ?: configSeconds).coerceAtLeast(floorSeconds)
