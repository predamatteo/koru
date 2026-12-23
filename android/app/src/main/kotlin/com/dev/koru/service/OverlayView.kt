package com.dev.koru.service

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.input.pointer.util.VelocityTracker
import androidx.compose.ui.input.pointer.util.addPointerInputChange
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.dev.koru.R
import com.dev.koru.overlay.BlockReason
import com.dev.koru.overlay.OverlayConfig
import kotlinx.coroutines.delay

// -----------------------------------------------------------------------------
// Compose UI dell'overlay di blocco Koru.
//
// ARCH-05: estratto da OverlayManager.kt per separare il RENDERING (queste
// @Composable pure, che ricevono dati + callback) dalla GESTIONE DELLA FINESTRA
// (OverlayManager: WindowManager addView/removeView, isShowing, BypassStore
// delegation). Nessun cambio di logica: le funzioni sono state spostate
// verbatim. L'unico punto di contatto con OverlayManager e' [BlockedScreen],
// invocato dal suo `setContent`; resta `internal` (stesso package/module).
// Le costanti colore sono `internal` perche' OverlayManager.show() le usa anche
// per il `darkColorScheme` dell'overlay.
// -----------------------------------------------------------------------------

/// Palette Koru (mirror di lib/core/constants/koru_colors.dart)
internal val KoruBgBase = Color(0xFF0E100F)
internal val KoruSurface = Color(0xFF1A1D1B)
internal val KoruPrimary = Color(0xFF5C8262)
internal val KoruTextPrimary = Color(0xFFE8E6E1)
internal val KoruTextSecondary = Color(0xFF8B8F8A)

/// State machine del CountdownButton. Sostituisce le magic string
/// "animating" / "paused" / "finished" usate in precedenza — i refactor
/// silenziosi di una stringa erano un magnete per bug.
private enum class CountdownPhase { ANIMATING, PAUSED, FINISHED }

@Composable
internal fun BlockedScreen(
    appLabel: String,
    profileTitle: String,
    reason: BlockReason,
    config: OverlayConfig,
    profileEmoji: String?,
    bypassPolicy: BypassPolicy,
    launching: Boolean,
    /// L'ultimo tap su una durata è stato RIFIUTATO da
    /// [SkipAllowanceStore.tryConsume]: budget del profilo finito. La
    /// schermata passa al lucchetto — il gate vero è già scattato lato
    /// service, qui si tratta solo di dirlo.
    skipDenied: Boolean = false,
    countdownFloorSec: Int = UiSettingsStore.DEFAULT_OVERLAY_COUNTDOWN_SECONDS,
    onGoHome: (forceHome: Boolean) -> Unit,
    onBypass: (durationMs: Long) -> Unit,
    onChallengeRequired: () -> Unit = {},
) {
    // Overlay completamente opaco (niente bleed-through dall'app bloccata
     // sottostante) + gradiente sottile dal colore palette al base dark.
    val gradientTop = Color(config.backgroundColorArgb)
    val gradient = Brush.verticalGradient(listOf(gradientTop, KoruBgBase))

    // Step "duration picker": quando true, sostituisce il contenuto
    // principale con il picker di durata per il bypass.
    var showDurationPicker by remember { mutableStateOf(false) }

    // Riferimento sempre aggiornato al callback: il blocco pointerInput viene
    // avviato una sola volta (key = Unit), rememberUpdatedState evita di
    // catturare una lambda stale se BlockedScreen ricompone.
    val goHomeNow by rememberUpdatedState(onGoHome)

    // Strategia di uscita per QUESTO blocco — la stessa che usa il ramo
    // automatico nel service (vedi [BlockExitPolicy]). Tenerla qui invece di
    // hardcodare `false` evita che l'uscita "a mano" diverga da quella
    // automatica: sul cap giornaliero il BACK risaliva lo stack interno
    // dell'app una schermata per volta invece di chiuderla.
    val exitForcesHome = BlockExitPolicy.forceHomeFor(reason)

    // Stesso motivo di [goHomeNow]: il pointerInput parte una volta sola, quindi
    // catturare `exitForcesHome` direttamente lo congelerebbe al valore della
    // prima composizione anche se il reason cambia sulla stessa finestra
    // (OverlayManager riusa la view, es. APP_BLOCKED → BYPASS_EXPIRED).
    val exitForcesHomeNow by rememberUpdatedState(exitForcesHome)

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(gradient)
            .pointerInput(Unit) {
                // Swipe-up (dal basso verso l'alto) = stessa azione di
                // "Don't open": chiude l'overlay e torna in home, SENZA aprire
                // l'app bloccata (onGoHome → performGoHomeForBlock +
                // dismiss lato service). Replica il gesto "home" di sistema, che
                // sull'overlay da solo non farebbe nulla. Solo verso l'alto: lo
                // swipe-down è ignorato. I tap su pulsanti/chip restano intatti
                // perché detectVerticalDragGestures scatta solo dopo il
                // touch-slop verticale (valore di piattaforma, ~8dp).
                //
                // Lo spazio richiesto è gateato dalla VELOCITÀ, non da una sola
                // distanza: flick veloce ⇒ SHORT_DP, trascinamento lento ⇒
                // LONG_DP. Vedi [shouldDismissOnSwipeUp] per il perché.
                val shortPx = SwipeDismissDefaults.SHORT_DP.dp.toPx()
                val longPx = SwipeDismissDefaults.LONG_DP.dp.toPx()
                val flingPx = SwipeDismissDefaults.FLING_DP_PER_SEC.dp.toPx()
                var dyTotal = 0f
                val velocityTracker = VelocityTracker()
                detectVerticalDragGestures(
                    onDragStart = {
                        dyTotal = 0f
                        velocityTracker.resetTracking()
                    },
                    onDragCancel = {
                        dyTotal = 0f
                        velocityTracker.resetTracking()
                    },
                    onVerticalDrag = { change, dy ->
                        dyTotal += dy
                        velocityTracker.addPointerInputChange(change)
                    },
                    onDragEnd = {
                        val velocityY = velocityTracker.calculateVelocity().y
                        if (shouldDismissOnSwipeUp(
                                dyTotalPx = dyTotal,
                                velocityYPxPerSec = velocityY,
                                shortPx = shortPx,
                                longPx = longPx,
                                flingPxPerSec = flingPx,
                            )
                        ) {
                            goHomeNow(exitForcesHomeNow)
                        }
                    },
                )
            },
        contentAlignment = Alignment.Center,
    ) {
        // Bypass concesso: l'app è GIÀ stata lanciata (startActivity dentro
        // onBypassOpen) ma la finestra resta montata ancora ~250ms per non
        // perdere la interaction grace del Background Activity Launch — il
        // dismiss è deliberatamente differito lato service. In quei frame NON
        // dobbiamo ridisegnare la schermata di blocco: era il bug "scelgo la
        // durata e per un secondo mi riappare l'overlay, poi si apre l'app".
        // Uscendo dal ramo picker (showDurationPicker torna false) l'intero
        // sottoalbero del blocco rientra in composizione e il CountdownButton,
        // che aveva perso i suoi `remember`, riparte da ANIMATING/0 → l'utente
        // rivede l'overlay iniziale col countdown daccapo. Qui ci fermiamo su
        // uno stato terminale neutro finché la finestra non viene smontata.
        if (launching) {
            LaunchingSection(appLabel = appLabel)
            return@Box
        }

        // Bypass TTL scaduto mentre utente era dentro l'app → non il
        // blocco "entry" classico ma un prompt di estensione (stile
        // minimalist_phone): "Time's up, vuoi altri N min o chiudi?"
        if (reason == BlockReason.BYPASS_EXPIRED) {
            ExtensionPromptSection(
                appLabel = appLabel,
                // Estendere È uno skip: se il budget del profilo è finito qui
                // non si offrono durate, si mostra il lucchetto e resta solo
                // "Close". Senza questo ramo il tetto era aggirabile senza mai
                // tornare a una schermata di blocco: bastava restare dentro
                // l'app e rinnovare a ogni scadenza.
                locked = skipDenied || !config.allowBypassAfterCountdown,
                skipAllowance = bypassPolicy.skipAllowance,
                durations = bypassPolicy.durations,
                onDurationChosen = { durationMs -> onBypass(durationMs) },
                // forceHome=true (vedi [BlockExitPolicy]): l'utente è DENTRO
                // l'app (TTL scaduto mentre era in foreground), non sta solo
                // provando ad entrare. "Close $app" implica buttare via la
                // task, non un semplice navigate-to-launcher.
                onCloseApp = { onGoHome(exitForcesHome) },
            )
            return@Box
        }

        if (showDurationPicker && !skipDenied) {
            DurationPickerSection(
                appLabel = appLabel,
                config = config,
                durations = bypassPolicy.durations,
                bypassCountToday = bypassPolicy.countToday,
                onDurationChosen = { durationMs ->
                    showDurationPicker = false
                    onBypass(durationMs)
                },
                onCancel = { showDurationPicker = false },
            )
            return@Box
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                // Il gradiente del Box padre resta edge-to-edge; qui incassiamo
                // solo il contenuto interattivo dentro status/nav bar così i
                // pulsanti non finiscono sotto le barre di sistema.
                .systemBarsPadding()
                .padding(horizontal = 32.dp, vertical = 48.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Spacer(Modifier.weight(1f))

            // Header: icona lineare per-reason tinta col verde Koru (mirror
            // delle icone outline dell'anteprima Flutter). Sostituisce le vecchie
            // emoji colorate per allinearsi al minimalismo dell'app.
            Icon(
                painter = painterResource(reasonIcon(reason)),
                contentDescription = null,
                tint = KoruPrimary,
                modifier = Modifier.size(64.dp),
            )
            Spacer(Modifier.height(28.dp))
            Text(
                text = reasonTitle(reason, config),
                color = KoruTextPrimary,
                fontSize = 26.sp,
                fontWeight = FontWeight.SemiBold,
                letterSpacing = (-0.2).sp,
                textAlign = TextAlign.Center,
            )
            Spacer(Modifier.height(10.dp))
            Text(
                text = config.messageSubtitle ?: stringResource(R.string.koru_overlay_paused_by, profileTitle),
                color = KoruTextPrimary.copy(alpha = 0.70f),
                fontSize = 15.sp,
                letterSpacing = 0.1.sp,
                textAlign = TextAlign.Center,
            )

            Spacer(Modifier.weight(1f))

            // Frizione progressiva: il countdown standard di OverlayConfig
            // (8s) è troppo basso quando l'utente sta provando a sforare un
            // limite per la 4ª volta — la BypassPolicy del USAGE_LIMIT non
            // strict lo allunga (15→30→60→120s).
            //
            // [countdownFloorSec] è la preferenza globale (Impostazioni ›
            // Disciplina › Timer dell'overlay) e si applica come PAVIMENTO su
            // entrambi — vedi [resolveCountdownSeconds] per il perché.
            val effectiveCountdownSec = resolveCountdownSeconds(
                configSeconds = config.countdownSeconds,
                overrideSeconds = bypassPolicy.countdownSecondsOverride,
                floorSeconds = countdownFloorSec,
            )

            // CTA primaria sopra: "Don't open" è l'azione che vogliamo
            // incoraggiare, quindi sta in cima; il timer/countdown (escape hatch
            // gateato da frizione) vive sotto.
            Button(
                onClick = { onGoHome(exitForcesHome) },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(56.dp),
                shape = RoundedCornerShape(16.dp),
                colors = ButtonDefaults.buttonColors(
                    containerColor = KoruTextPrimary,
                    contentColor = Color(config.backgroundColorArgb),
                ),
            ) {
                Text(
                    stringResource(R.string.koru_overlay_dont_open, appLabel),
                    fontSize = 16.sp,
                    fontWeight = FontWeight.Medium,
                    letterSpacing = 0.2.sp,
                )
            }
            Spacer(Modifier.height(16.dp))

            // In strict mode (allowBypassAfterCountdown=false) NON renderiamo
            // il CountdownButton: il suo unico scopo è gateare il bypass con
            // frizione, ma senza bypass è solo un pulsante "Open $appLabel"
            // che non fa niente al tap (bug osservato: utente aspetta 8s
            // di countdown su strict, tappa "Open instagram", nulla succede).
            // Mostriamo invece un lock indicator non-actionable per dare
            // feedback visivo dello stato bloccato; l'unica CTA è "Don't open".
            if (config.allowBypassAfterCountdown && !skipDenied) {
                // Il pause-toggle è un escape hatch: clicchi sul countdown → si
                // ferma il timer → infinitamente. Per i blocchi "duri" (USAGE_LIMIT,
                // BYPASS_EXPIRED) lo disabilitiamo, lasciandolo solo nei flow
                // mindful (APP_BLOCKED entry) dove la pausa fa parte dell'UX.
                CountdownButton(
                    durationMs = effectiveCountdownSec * 1000,
                    // Il testo dice dove porta il tap. Con il challenge lock
                    // attivo NON apre l'app: porta a un puzzle. Prometterlo
                    // come "Open $appLabel" farebbe sembrare un guasto il
                    // salto in Koru che segue.
                    finishedText = if (bypassPolicy.requiresChallenge) {
                        stringResource(R.string.koru_overlay_solve_to_open)
                    } else {
                        stringResource(R.string.koru_overlay_open, appLabel)
                    },
                    pauseAllowed = bypassPolicy.pauseAllowed,
                    onTapAfterFinish = {
                        // La sfida si può disegnare solo in Dart (il Kotlin non
                        // conosce i glifi): qui usciamo dall'overlay e lasciamo
                        // che sia Koru a fare il puzzle. Al ritorno il
                        // lasciapassare spegne `requiresChallenge` e questo
                        // stesso tap apre il picker delle durate.
                        if (bypassPolicy.requiresChallenge) {
                            onChallengeRequired()
                        } else {
                            showDurationPicker = true
                        }
                    },
                )

                if (bypassPolicy.requiresChallenge) {
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = stringResource(R.string.koru_overlay_protected),
                        color = KoruTextPrimary.copy(alpha = 0.60f),
                        fontSize = 12.sp,
                        letterSpacing = 0.3.sp,
                    )
                }

                if (bypassPolicy.countToday > 0) {
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = stringResource(R.string.koru_overlay_bypassed_today, bypassPolicy.countToday),
                        color = KoruTextPrimary.copy(alpha = 0.60f),
                        fontSize = 12.sp,
                        letterSpacing = 0.3.sp,
                    )
                }

                // Budget di skip del profilo. Mostrato PRIMA di spenderlo: è
                // l'informazione che rende la scelta consapevole ("me ne resta
                // uno solo") invece di una sorpresa al blocco successivo.
                val skips = bypassPolicy.skipAllowance
                if (skips != null && !skips.unlimited) {
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = pluralStringResource(
                            R.plurals.koru_overlay_skips_left,
                            skips.remaining,
                            skips.remaining,
                        ),
                        color = KoruTextPrimary.copy(alpha = 0.60f),
                        fontSize = 12.sp,
                        letterSpacing = 0.3.sp,
                    )
                }
            } else {
                LockedIndicator(
                    reason = reason,
                    skipAllowance = bypassPolicy.skipAllowance,
                )
            }
        }
    }
}

@Composable
private fun DurationPickerSection(
    appLabel: String,
    config: OverlayConfig,
    durations: List<Pair<String, Long>>,
    bypassCountToday: Int,
    onDurationChosen: (Long) -> Unit,
    onCancel: () -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            // Contenuto nell'area sicura; il gradiente edge-to-edge è sul Box padre.
            .systemBarsPadding()
            .padding(horizontal = 32.dp, vertical = 48.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Spacer(Modifier.weight(1f))

        Icon(
            painter = painterResource(R.drawable.ic_block_hourglass),
            contentDescription = null,
            tint = KoruPrimary,
            modifier = Modifier.size(64.dp),
        )
        Spacer(Modifier.height(28.dp))
        Text(
            text = stringResource(R.string.koru_overlay_how_long),
            color = KoruTextPrimary,
            fontSize = 26.sp,
            fontWeight = FontWeight.SemiBold,
            letterSpacing = (-0.2).sp,
            textAlign = TextAlign.Center,
        )
        Spacer(Modifier.height(10.dp))
        Text(
            text = if (bypassCountToday > 0) {
                stringResource(
                    R.string.koru_overlay_bypass_number,
                    appLabel,
                    bypassCountToday + 1,
                )
            } else {
                stringResource(R.string.koru_overlay_blocked_again, appLabel)
            },
            color = KoruTextPrimary.copy(alpha = 0.70f),
            fontSize = 15.sp,
            letterSpacing = 0.1.sp,
            textAlign = TextAlign.Center,
        )

        Spacer(Modifier.height(40.dp))

        durations.forEach { (label, durationMs) ->
            DurationOptionButton(
                label = label,
                onClick = { onDurationChosen(durationMs) },
            )
            Spacer(Modifier.height(12.dp))
        }

        Spacer(Modifier.weight(1f))

        TextButton(onClick = onCancel) {
            Text(
                stringResource(R.string.koru_overlay_cancel),
                color = KoruTextPrimary.copy(alpha = 0.70f),
                fontSize = 14.sp,
            )
        }
    }
}

/// Stato terminale fra il tap su una durata e lo smontaggio della finestra.
/// Deve leggersi come una transizione di lancio, MAI come un nuovo blocco:
/// niente icona del reason, niente countdown, nessuna CTA su cui l'utente
/// possa tornare a tappare mentre l'app sta già aprendosi.
@Composable
private fun LaunchingSection(appLabel: String) {
    Text(
        text = stringResource(R.string.koru_overlay_opening, appLabel),
        color = KoruTextPrimary.copy(alpha = 0.70f),
        fontSize = 15.sp,
        letterSpacing = 0.1.sp,
        textAlign = TextAlign.Center,
        modifier = Modifier.padding(horizontal = 32.dp),
    )
}

@Composable
private fun DurationOptionButton(
    label: String,
    onClick: () -> Unit,
) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(56.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(KoruTextPrimary.copy(alpha = 0.10f))
            .clickable { onClick() },
        contentAlignment = Alignment.Center,
    ) {
        Text(
            label,
            color = KoruTextPrimary,
            fontSize = 17.sp,
            fontWeight = FontWeight.Medium,
        )
    }
}

/// Prompt mostrato quando scade il TTL di un bypass e l'utente e'
/// ancora dentro l'app (BlockReason.BYPASS_EXPIRED). Copia dal pattern
/// minimalist_phone: estensione granulare + "Close" esplicito.
@Composable
private fun ExtensionPromptSection(
    appLabel: String,
    durations: List<Pair<String, Long>>,
    onDurationChosen: (Long) -> Unit,
    onCloseApp: () -> Unit,
    locked: Boolean = false,
    skipAllowance: SkipAllowanceState? = null,
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            // Contenuto nell'area sicura; il gradiente edge-to-edge è sul Box padre.
            .systemBarsPadding()
            .padding(horizontal = 32.dp, vertical = 48.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Spacer(Modifier.weight(1f))

        Icon(
            painter = painterResource(R.drawable.ic_block_alarm),
            contentDescription = null,
            tint = KoruPrimary,
            modifier = Modifier.size(64.dp),
        )
        Spacer(Modifier.height(28.dp))
        Text(
            text = stringResource(R.string.koru_overlay_times_up),
            color = KoruTextPrimary,
            fontSize = 26.sp,
            fontWeight = FontWeight.SemiBold,
            letterSpacing = (-0.2).sp,
            textAlign = TextAlign.Center,
        )
        Spacer(Modifier.height(10.dp))
        Text(
            text = if (locked) {
                stringResource(R.string.koru_overlay_no_more_time, appLabel)
            } else {
                stringResource(R.string.koru_overlay_how_much_longer, appLabel)
            },
            color = KoruTextPrimary.copy(alpha = 0.70f),
            fontSize = 15.sp,
            letterSpacing = 0.1.sp,
            textAlign = TextAlign.Center,
        )

        Spacer(Modifier.height(40.dp))

        if (locked) {
            LockedIndicator(
                reason = BlockReason.BYPASS_EXPIRED,
                skipAllowance = skipAllowance,
            )
        } else {
            durations.forEach { (label, durationMs) ->
                DurationOptionButton(
                    label = "+$label",
                    onClick = { onDurationChosen(durationMs) },
                )
                Spacer(Modifier.height(12.dp))
            }
        }

        Spacer(Modifier.weight(1f))

        Button(
            onClick = onCloseApp,
            modifier = Modifier
                .fillMaxWidth()
                .height(56.dp),
            shape = RoundedCornerShape(16.dp),
            colors = ButtonDefaults.buttonColors(
                containerColor = KoruTextPrimary,
                contentColor = KoruBgBase,
            ),
        ) {
            Text(
                stringResource(R.string.koru_overlay_close, appLabel),
                fontSize = 16.sp,
                fontWeight = FontWeight.Medium,
                letterSpacing = 0.2.sp,
            )
        }
    }
}

/// Indicatore non-actionable mostrato al posto del CountdownButton quando
/// `allowBypassAfterCountdown == false` (strict mode). Comunica lo stato
/// bloccato senza promettere un'azione che il sistema non permette.
@Composable
private fun LockedIndicator(
    reason: BlockReason,
    skipAllowance: SkipAllowanceState? = null,
) {
    // Il lucchetto deve dire PERCHÉ non c'è la via d'uscita, altrimenti un
    // blocco senza skip e un blocco che li ha finiti sono indistinguibili — e
    // il secondo sembra un guasto a chi sa di averne avuti.
    val text = when {
        reason == BlockReason.USAGE_LIMIT -> "🔒  " + stringResource(R.string.koru_overlay_locked_tomorrow)
        skipAllowance != null && skipAllowance.allowance > 0 -> "🔒  " + stringResource(R.string.koru_overlay_no_skips_left)
        skipAllowance != null -> "🔒  " + stringResource(R.string.koru_overlay_no_skips_allowed)
        else -> "🔒  " + stringResource(R.string.koru_overlay_locked)
    }
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(64.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(KoruTextPrimary.copy(alpha = 0.06f)),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text,
            color = KoruTextPrimary.copy(alpha = 0.60f),
            fontSize = 15.sp,
            fontWeight = FontWeight.Medium,
        )
    }
}

@Composable
private fun CountdownButton(
    durationMs: Int,
    finishedText: String,
    pauseAllowed: Boolean,
    onTapAfterFinish: () -> Unit,
) {
    // State machine: ANIMATING ↔ PAUSED → FINISHED.
    var phase by remember { mutableStateOf(CountdownPhase.ANIMATING) }
    var elapsedMs by remember { mutableStateOf(0L) }
    val progress = (elapsedMs.toFloat() / durationMs).coerceIn(0f, 1f)
    val totalSec = durationMs / 1000
    val remainingSec = ((1f - progress) * totalSec).toInt().coerceAtLeast(0) +
        if (progress < 1f) 1 else 0

    // Tick every 250ms while animating. Prima era 50ms (20Hz): ricomposizione
    // 20×/sec di un Box+Text non fa praticamente differenza visiva e brucia
    // CPU/battery quando l'overlay resta sul cellulare anche pochi secondi.
    // 250ms (4Hz) è sufficiente per il rendering smooth del countdown
    // numerico (1 secondo cambia di solo 0.25 unità) e taglia 5x il lavoro.
    LaunchedEffect(phase) {
        if (phase != CountdownPhase.ANIMATING) return@LaunchedEffect
        while (phase == CountdownPhase.ANIMATING && elapsedMs < durationMs) {
            delay(250L)
            elapsedMs += 250L
        }
        if (elapsedMs >= durationMs && phase == CountdownPhase.ANIMATING) {
            phase = CountdownPhase.FINISHED
        }
    }

    val display = when (phase) {
        CountdownPhase.FINISHED -> finishedText
        CountdownPhase.PAUSED -> stringResource(R.string.koru_overlay_paused)
        CountdownPhase.ANIMATING -> remainingSec.toString()
    }

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(64.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(KoruTextPrimary.copy(alpha = 0.10f))
            .clickable {
                when (phase) {
                    // Pausa disabilitata sui blocchi "duri": rimuove l'escape
                    // hatch del countdown infinito-pausabile (l'utente
                    // toccava il countdown per fermarlo, sceglieva di
                    // calmarsi e poi ripartiva — soft-bypass gratuito).
                    CountdownPhase.ANIMATING -> if (pauseAllowed) phase = CountdownPhase.PAUSED
                    CountdownPhase.PAUSED -> phase = CountdownPhase.ANIMATING
                    CountdownPhase.FINISHED -> onTapAfterFinish()
                }
            },
    ) {
        // Fill bar (from left)
        Box(
            modifier = Modifier
                .fillMaxWidth(progress)
                .height(64.dp)
                .background(KoruTextPrimary.copy(alpha = 0.30f)),
        )
        // Centered text
        Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            Text(
                display,
                color = KoruTextPrimary,
                fontSize = if (phase == CountdownPhase.FINISHED) 17.sp else 30.sp,
                fontWeight =
                    if (phase == CountdownPhase.FINISHED) FontWeight.Medium else FontWeight.SemiBold,
            )
        }
    }
}

/// Icona lineare per-reason (vector drawable in res/drawable). Mirror, dove
/// esistono, delle icone outline dell'anteprima Flutter (block_overlay_screen):
/// spa / layers_clear / language; hourglass e alarm coprono i due reason
/// solo-nativi (USAGE_LIMIT, BYPASS_EXPIRED).
private fun reasonIcon(reason: BlockReason): Int = when (reason) {
    BlockReason.SECTION_BLOCKED -> R.drawable.ic_block_layers_clear
    BlockReason.WEBSITE_BLOCKED -> R.drawable.ic_block_language
    BlockReason.APP_BLOCKED -> R.drawable.ic_block_spa
    BlockReason.USAGE_LIMIT -> R.drawable.ic_block_hourglass
    BlockReason.BYPASS_EXPIRED -> R.drawable.ic_block_alarm
}

@Composable
private fun reasonTitle(reason: BlockReason, config: OverlayConfig): String =
    config.messageTitle ?: when (reason) {
        BlockReason.SECTION_BLOCKED -> stringResource(R.string.koru_overlay_title_section)
        BlockReason.WEBSITE_BLOCKED -> stringResource(R.string.koru_overlay_title_website)
        BlockReason.APP_BLOCKED -> stringResource(R.string.koru_overlay_title_app)
        BlockReason.USAGE_LIMIT -> stringResource(R.string.koru_overlay_title_limit)
        BlockReason.BYPASS_EXPIRED -> stringResource(R.string.koru_overlay_times_up)
    }
