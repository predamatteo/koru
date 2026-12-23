package com.dev.koru.service

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.res.Configuration
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat
import com.dev.koru.MainActivity
import com.dev.koru.R
import com.dev.koru.channels.PermissionMethodChannel
import com.dev.koru.channels.ProfileMethodChannel
import com.dev.koru.channels.ServiceEventChannel
import com.dev.koru.db.NativeAppRelation
import com.dev.koru.db.NativeDatabase
import com.dev.koru.db.NativeProfile
import com.dev.koru.overlay.BlockReason
import com.dev.koru.overlay.OverlayConfig
import com.dev.koru.strictmode.StrictModeFailSafe
import org.json.JSONObject

class LockForegroundService : Service() {

    companion object {
        private const val TAG = "LockForegroundService"
        const val CHANNEL_ID = "koru_service"
        const val NOTIFICATION_ID = 1
        private const val ENGINE_OFF_CHANNEL_ID = "koru_engine_off"
        private const val ENGINE_OFF_NOTIFICATION_ID = 2
        const val ACTION_START = "com.dev.koru.START_BLOCKING"
        const val ACTION_STOP = "com.dev.koru.STOP_BLOCKING"

        @Volatile
        var isRunning = false
            private set

        @Volatile
        private var currentLockRunnable: LockRunnable? = null

        /// Avvia il service di backup se c'è qualcosa da far rispettare (un cap o
        /// un profilo acceso). Chiamata all'apertura dell'app E a ogni modifica
        /// di profili o limiti: senza la seconda, il primo profilo creato
        /// restava senza rete di sicurezza fino al riavvio di Koru.
        fun ensureStarted(context: Context) {
            if (isRunning) return
            val app = context.applicationContext
            Thread {
                val needed = AppUsageLimitsStore.read(app).isNotEmpty() || try {
                    NativeDatabase.getEnabledProfiles(app).isNotEmpty()
                } catch (_: Exception) {
                    false
                }
                if (needed) Handler(Looper.getMainLooper()).post { start(app) }
            }.start()
        }

        private fun start(app: Context) {
            if (isRunning) return
            try {
                app.startForegroundService(
                    Intent(app, LockForegroundService::class.java).setAction(ACTION_START),
                )
            } catch (e: Exception) {
                Log.e(TAG, "Avvio del service di backup fallito", e)
            }
        }

        fun triggerProfileReload() {
            Log.d(TAG, "triggerProfileReload called")
            // CR-05: NON chiudere il DB qui. Questa funzione gira sul MAIN
            // thread (broadcast RELOAD_PROFILES / chiamata da channel), mentre
            // LockRunnable itera i cursori sul "BlockingThread". Una close()
            // dal main thread mentre il worker sta scorrendo un cursore
            // causava IllegalStateException/SQLiteException a metà iterazione,
            // abortendo loadProfiles e lasciando l'enforcement su dati vuoti o
            // parziali. Ci limitiamo a settare il flag: il worker riapre/ricarica
            // alla sua prossima tick (controlla needsReload a OGNI giro del loop,
            // PRIMA dello sleep ⇒ reload pronto, nessun enforcement gap). La
            // connection resta aperta ed è fine tenerla così: Drift usa un handle
            // separato e l'open nativo è idempotente. Identico al pattern di
            // KoruAccessibilityService.loadProfiles, che per lo STESSO motivo non
            // chiama mai close() (close solo in onDestroy).
            currentLockRunnable?.needsReload = true
        }
    }

    private var blockingThread: Thread? = null
    private var lockRunnable: LockRunnable? = null
    private var overlayManager: OverlayManager? = null

    /// Silenziamento media, gemello di quello dell'AccessibilityService.
    ///
    /// Deve esistere anche qui: questo path è attivo esattamente quando l'OEM
    /// ha ucciso l'AccessibilityService, cioè quando l'enforcement è già più
    /// fragile. Un fix che vivesse solo nel path primario lascerebbe il bug
    /// intatto su ColorOS/MIUI — la stessa classe di divergenza già nota fra
    /// checkAppBlocking e checkWebsiteBlocking.
    private var mediaSilencer: MediaSilencer? = null
    private var reloadReceiver: BroadcastReceiver? = null

    /// Handler sul main looper. Tutte le chiamate a WindowManager.addView /
    /// removeView devono essere fatte da qui (Compose lo richiede, e
    /// WindowManager su alcuni device crasha se chiamato da thread di
    /// background con eccezioni opache). LockRunnable invoca i callback
    /// dal suo polling thread, quindi qui wrappiamo tutto in mainHandler.post.
    private val mainHandler: Handler = Handler(Looper.getMainLooper())

    /// NOTA STORICA: qui c'era un PARTIAL_WAKE_LOCK ("Koru::Blocking") acquisito
    /// per 10 min all'avvio del service. È stato rimosso perché:
    /// - Il polling reale è 5s (accessibility vivo) o 10s (schermo off);
    ///   serve davvero 300ms solo nel BACKUP path (accessibility morto), che è
    ///   uno scenario d'emergenza, non lo stato comune.
    /// - L'FGS già garantisce al processo priorità di scheduling sufficiente
    ///   per un poll così rado; non serve forzare la CPU sveglia.
    /// - OEM aggressivi (Oppo/ColorOS, OnePlus, MIUI) flaggano i partial wake
    ///   lock lunghi con la notifica "X sta scaricando la batteria, ottimizza
    ///   ora" anche quando il consumo reale è trascurabile. Per il nostro use
    ///   case il wake lock era pessimismo prematuro: costava molto in
    ///   percezione utente per zero beneficio tangibile.
    /// - Durante doze l'utente NON sta usando app → il blocking non serve
    ///   svegliarsi; quando torna interactive il loop riparte naturalmente.

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        overlayManager = OverlayManager(applicationContext)
        mediaSilencer = MediaSilencer(
            focus = AndroidAudioFocusPort(applicationContext),
            sessions = AndroidMediaSessionPort(applicationContext),
            schedule = { r, delay -> mainHandler.postDelayed(r, delay) },
            cancel = { r -> mainHandler.removeCallbacks(r) },
        )
        overlayManager?.onReturnHome = { _ ->
            // Tap "Don't open" sull'overlay: l'utente vuole tornare alla
            // home del DISPOSITIVO (launcher di default), non a Koru.
            // performGoHome qui usa Intent(ACTION_MAIN, CATEGORY_HOME)
            // che il sistema dispatcha al default launcher — comportamento
            // corretto: se Koru non e' default, va sul launcher di stock.
            //
            // Stale-guard: se il foreground reale non coincide col target
            // dell'overlay (es. dialog di sistema ha rubato il focus, o
            // un altro process ha portato avanti un'app non bloccata in
            // una race rispetto al backup poller), NON lanciamo HOME —
            // chiuderemmo l'app innocente. Solo dismiss dell'overlay.
            val targetPkg = overlayManager?.currentPackageName ?: ""
            val realFg = ForegroundDetector.detect(applicationContext)?.primaryPackage
            val stale = targetPkg.isNotEmpty() && realFg != null && realFg != targetPkg
            if (stale) {
                Log.w(TAG, "STALE overlay click (backup path): target=$targetPkg realFg=$realFg — dismiss only")
                dismissOverlay()
            } else {
                performGoHome()
                dismissOverlay()
            }
        }
        // Sfida di sblocco per i cap con `challengeLock`. Va cablata ANCHE qui:
        // questo è il path di backup che regge quando l'AccessibilityService
        // viene killato dall'OEM, e senza il callback il pulsante "Solve to
        // open" resterebbe inerte proprio nello scenario in cui l'utente non
        // ha altre strade.
        overlayManager?.onUnlockChallengeRequired = { pkg ->
            Log.i(TAG, "USAGE-LIMIT challenge required for $pkg (backup path) → apro Koru")
            dismissOverlay()
            try {
                val intent = Intent(
                    applicationContext,
                    com.dev.koru.MainActivity::class.java,
                ).apply {
                    addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_CLEAR_TOP or
                            Intent.FLAG_ACTIVITY_REORDER_TO_FRONT,
                    )
                    putExtra(KoruAccessibilityService.EXTRA_REQUIRE_USAGE_CHALLENGE, true)
                    putExtra(KoruAccessibilityService.EXTRA_USAGE_CHALLENGE_PACKAGE, pkg)
                }
                startActivity(intent)
            } catch (e: Exception) {
                // Direzione sicura: l'utente resta senza bypass.
                Log.e(TAG, "Impossibile aprire la sfida di sblocco per $pkg", e)
            }
        }
        // O8: wiring del bypass timed. Quando l'utente sceglie una durata
        // dal duration picker, OverlayManager invoca questo callback
        // (l'OverlayManager si è già marcato il bypass internamente via
        // markBypassed, ma lo rimarchiamo qui per esplicitezza in caso
        // il flusso cambi in futuro). Lanciamo l'app target.
        overlayManager?.onBypassOpen = { pkg, durationMs, domain ->
            // Propaga il MOTIVO del blocco corrente nel bypass (coerente col
            // mark interno di OverlayManager.show): serve a isLimitBypassActive
            // per non far sì che un bypass di profilo sospenda il cap giornaliero.
            OverlayManager.markBypassed(
                pkg,
                durationMs,
                domain,
                overlayManager?.currentReason() ?: BlockReason.APP_BLOCKED,
            )
            try {
                val launch = packageManager.getLaunchIntentForPackage(pkg)
                launch?.flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
                launch?.let { startActivity(it) }
            } catch (e: Exception) {
                Log.e(TAG, "Failed to launch bypassed app $pkg", e)
            }
            // resume=true: l'utente ha scelto di aprire comunque, quindi la
            // riproduzione va ripresa attivamente (unico caso — vedi
            // [MediaSilencer.release]).
            dismissOverlay(resume = true)
        }

        // Listen for RELOAD_PROFILES broadcasts sent by ProfileMethodChannel.
        reloadReceiver = object : BroadcastReceiver() {
            override fun onReceive(ctx: Context?, intent: Intent?) {
                if (intent?.action == ProfileMethodChannel.ACTION_RELOAD_PROFILES) {
                    triggerProfileReload()
                }
            }
        }
        val filter = IntentFilter(ProfileMethodChannel.ACTION_RELOAD_PROFILES)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(reloadReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(reloadReceiver, filter)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopBlocking()
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
                return START_NOT_STICKY
            }
            else -> {
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        startForeground(
                            NOTIFICATION_ID,
                            createNotification(),
                            android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                        )
                    } else {
                        startForeground(NOTIFICATION_ID, createNotification())
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "startForeground failed", e)
                }
                startBlocking()
                return START_STICKY
            }
        }
    }

    /// O10: il Service NON riceve onConfigurationChanged automaticamente
    /// se non c'è override (lo riceve solo se è registrato a quei changes
    /// nel manifest, ma per Service è di default). Comunque, override
    /// esplicito per propagare al WindowManager dell'overlay.
    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        overlayManager?.onConfigurationChanged()
    }

    override fun onDestroy() {
        stopBlocking()
        overlayManager?.destroy()
        overlayManager = null
        // Rilascio SINCRONO: stopBlocking() smonta l'overlay con un post sul
        // main handler, che in teardown non è una garanzia. Il silenzio non
        // deve poter sopravvivere al servizio che lo teneva.
        mediaSilencer?.release()
        mediaSilencer = null
        reloadReceiver?.let {
            try { unregisterReceiver(it) } catch (_: Exception) {}
        }
        reloadReceiver = null
        super.onDestroy()
    }

    private fun setBlockingPersistenceFlag(active: Boolean) {
        getSharedPreferences("koru_prefs", MODE_PRIVATE)
            .edit()
            .putBoolean("blocking_was_active", active)
            .apply()
    }

    private fun startBlocking() {
        if (isRunning) return

        setBlockingPersistenceFlag(true)

        // SEC-02: anche dal processo main, all'avvio dell'enforcement, ri-arma
        // lo strict mode se rileviamo la firma del Clear-data-con-strict-attivo
        // (device admin attivo + store vergine). Idempotente con il check
        // dell'AccessibilityService.
        try {
            StrictModeFailSafe.checkAndReassert(applicationContext)
        } catch (e: Exception) {
            Log.w(TAG, "StrictModeFailSafe check failed: ${e.message}")
        }

        lockRunnable = LockRunnable(
            context = applicationContext,
            onBlock = { packageName, appLabel, profile, relation, intervals ->
                Log.d(TAG, "[BACKUP] Blocking $packageName (${profile.title})")
                // Stessa policy del path primario: budget di skip del profilo
                // (tetto esaurito ⇒ lucchetto invece del countdown). Se questo
                // ramo divergesse, morire l'AccessibilityService diventerebbe
                // un modo per riavere gli "Apri comunque".
                val (config, skipPolicy) = SkipAllowancePolicy.buildProfileBlockOverlay(
                    context = applicationContext,
                    profile = profile,
                    intervals = intervals,
                    baseConfig = OverlayConfig.fromJsonString(relation?.overlayConfigJson),
                )
                // O9: addView/setContent richiedono main thread. Senza
                // mainHandler.post abbiamo visto rare CalledFromWrongThread
                // su alcuni Samsung quando il polling thread è particolarmente
                // veloce a beccare il foreground change.
                mainHandler.post {
                    overlayManager?.show(
                        packageName = packageName,
                        appLabel = appLabel,
                        profileTitle = profile.title,
                        reason = BlockReason.APP_BLOCKED,
                        config = config,
                        profileEmoji = profile.emoji,
                        bypassPolicy = skipPolicy,
                    )
                    silenceMediaFor(packageName, BlockReason.APP_BLOCKED)
                }
                // Forziamo HOME anche dal foreground service: se siamo qui
                // l'AccessibilityService è morto, quindi non ci possiamo
                // più affidare al broadcast ACTION_GO_HOME (cadrebbe nel
                // vuoto). Il launch HOME via Intent funziona da qualunque
                // processo / device, indipendente da accessibility.
                performGoHome()
                sendBlockingEvent(true, packageName, profile)
            },
            onLimitBlock = { packageName, appLabel, limitMinutes, todayMs, profile, intervals ->
                Log.d(TAG, "[BACKUP] Daily limit block $packageName (${todayMs / 60_000}/${limitMinutes}min)")
                // Stessa policy del path primario (KoruAccessibilityService):
                // strict ⇒ no "Open anyway"; non-strict ⇒ progressive friction
                // (countdown crescente, durate decrescenti). Coerenza tra
                // primary path e backup è critica: se divergono, l'utente
                // vede comportamenti diversi quando il servizio accessibility
                // muore vs è vivo.
                val isStrict = AppUsageLimitsStore.entryFor(
                    applicationContext, packageName,
                )?.strict ?: true
                // O14: passiamo baseConfig=DEFAULT esplicito; il caller del
                // KoruAccessibilityService passa il config custom della
                // app/profilo, qui non abbiamo accesso al relation (è
                // un block USAGE_LIMIT, non profile-scoped), quindi default.
                val (limitCfg, limitPolicy) = OverlayPolicies.buildUsageLimitOverlay(
                    context = applicationContext,
                    pkg = packageName,
                    isStrict = isStrict,
                )
                // Come nel path primario: se un profilo blocca la stessa app,
                // il cap eredita il suo budget di skip. Un solo slot di bypass
                // per package, quindi l'"Open anyway" del cap sospenderebbe
                // anche il blocco di profilo.
                val (cfg, policy) = SkipAllowancePolicy.mergeSkipAllowance(
                    policy = limitPolicy,
                    config = limitCfg,
                    state = profile?.let {
                        SkipAllowancePolicy.stateFor(applicationContext, it, intervals)
                    },
                )
                mainHandler.post {
                    overlayManager?.show(
                        packageName = packageName,
                        appLabel = appLabel,
                        profileTitle = OverlayPolicies.limitTitle(this, isStrict),
                        reason = BlockReason.USAGE_LIMIT,
                        config = cfg,
                        profileEmoji = "⏳", // ⏳
                        bypassPolicy = policy,
                    )
                    silenceMediaFor(packageName, BlockReason.USAGE_LIMIT)
                }
                performGoHome()
            },
            onUnblock = {
                Log.d(TAG, "[BACKUP] Unblocking")
                mainHandler.post { dismissOverlay() }
                sendBlockingEvent(false, "", null)
            },
            onPrimaryEngineChanged = { alive -> mainHandler.post { onEngineChanged(alive) } },
        )

        currentLockRunnable = lockRunnable

        blockingThread = Thread(lockRunnable, "BlockingThread").apply {
            isDaemon = true
            start()
        }

        isRunning = true
        sendServiceStateEvent(true)
        Log.i(TAG, "Blocking service started")
    }

    /// Gemello di `KoruAccessibilityService.silenceMediaFor`: da chiamare
    /// subito dopo ogni `overlayManager?.show(...)`. Qui l'app bloccata è
    /// sempre in foreground (il poller la rileva proprio perché lo è).
    private fun silenceMediaFor(packageName: String, reason: BlockReason) {
        mediaSilencer?.silence(
            packageName,
            MediaSilencePolicy.intentFor(reason, blockedPkgIsForeground = true),
        )
    }

    /// Smonta l'overlay e rilascia il silenzio insieme — vedi l'invariante in
    /// `KoruAccessibilityService.dismissOverlay`.
    private fun dismissOverlay(resume: Boolean = false) {
        overlayManager?.dismiss()
        mediaSilencer?.release(resume)
    }

    private fun stopBlocking() {
        getSystemService(NotificationManager::class.java).cancel(ENGINE_OFF_NOTIFICATION_ID)
        engineAlive = true
        lockRunnable?.isRunning = false
        blockingThread?.interrupt()
        blockingThread = null
        lockRunnable = null
        currentLockRunnable = null
        mainHandler.post { dismissOverlay() }
        isRunning = false
        setBlockingPersistenceFlag(false)
        sendServiceStateEvent(false)
        Log.i(TAG, "Blocking service stopped")
    }

    fun reloadProfiles() {
        lockRunnable?.reloadProfiles()
    }

    /**
     * Manda l'utente alla home screen senza dipendere dall'AccessibilityService.
     *
     * Path primario: `Intent(ACTION_MAIN, CATEGORY_HOME)` con `NEW_TASK` →
     * il sistema sa risolvere questo intent verso il default launcher
     * (o il chooser se non impostato). Funziona da qualunque processo,
     * non richiede privilegi speciali, indipendente dall'OEM.
     *
     * Fallback: il vecchio broadcast a `ACTION_GO_HOME` che l'AccessibilityService
     * captura per chiamare `GLOBAL_ACTION_HOME`. Se il path primario fallisce
     * per qualunque motivo (raro ma possibile su ROM custom), ci aggrappiamo
     * a quello.
     *
     * Perché questa modifica: se l'utente è qui via foreground service
     * di backup, è proprio perché l'AccessibilityService NON sta funzionando;
     * il broadcast cadrebbe nel vuoto e l'utente resterebbe dentro l'app
     * bloccata anche con l'overlay sopra.
     */
    private fun performGoHome() {
        try {
            val home = Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_HOME)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            startActivity(home)
        } catch (e: Exception) {
            Log.w(TAG, "Direct HOME intent failed, falling back to broadcast", e)
            sendBroadcast(
                Intent("com.dev.koru.ACTION_GO_HOME").apply { setPackage(packageName) },
            )
        }
    }

    private fun sendServiceStateEvent(running: Boolean) {
        val json = JSONObject().apply {
            put("type", "SERVICE_STATE")
            put("running", running)
        }
        ServiceEventChannel.sendEvent(json.toString())
    }

    private fun sendBlockingEvent(isBlocking: Boolean, packageName: String, profile: NativeProfile?) {
        val json = JSONObject().apply {
            put("type", "BLOCKING_STATE")
            put("isBlocking", isBlocking)
            put("packageName", packageName)
            put("profileId", profile?.id ?: -1)
            put("profileTitle", profile?.title ?: "")
        }
        ServiceEventChannel.sendEvent(json.toString())
    }

    private fun createNotificationChannel() {
        val channel = NotificationChannel(
            CHANNEL_ID,
            getString(R.string.koru_service_channel_title),
            NotificationManager.IMPORTANCE_LOW
        ).apply {
            description = getString(R.string.koru_service_channel_description)
            setShowBadge(false)
        }
        // Canale separato: quello del servizio è silenzioso, questo deve farsi
        // notare perché segnala che il blocco è (quasi tutto) spento.
        val engineOff = NotificationChannel(
            ENGINE_OFF_CHANNEL_ID,
            getString(R.string.koru_engine_off_channel_title),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply { description = getString(R.string.koru_engine_off_channel_description) }
        getSystemService(NotificationManager::class.java)
            .createNotificationChannels(listOf(channel, engineOff))
    }

    /// `false` ⇒ l'AccessibilityService è spento: restano solo i blocchi delle
    /// app via polling, siti e sezioni in-app no. La notifica deve dirlo.
    private var engineAlive = true

    private fun onEngineChanged(alive: Boolean) {
        if (!isRunning) return
        engineAlive = alive
        val nm = getSystemService(NotificationManager::class.java)
        nm.notify(NOTIFICATION_ID, createNotification())
        if (alive) {
            nm.cancel(ENGINE_OFF_NOTIFICATION_ID)
            return
        }
        nm.notify(
            ENGINE_OFF_NOTIFICATION_ID,
            NotificationCompat.Builder(this, ENGINE_OFF_CHANNEL_ID)
                .setContentTitle(getString(R.string.koru_engine_off_title))
                .setContentText(getString(R.string.koru_engine_off_text))
                .setStyle(
                    NotificationCompat.BigTextStyle()
                        .bigText(getString(R.string.koru_engine_off_text)),
                )
                .setSmallIcon(R.drawable.ic_notification_koru)
                .setContentIntent(accessibilitySettingsPendingIntent())
                .setAutoCancel(true)
                .build(),
        )
    }

    private fun accessibilitySettingsPendingIntent(): PendingIntent {
        val candidates = PermissionMethodChannel.accessibilitySettingsIntents(this)
        val intent = candidates.firstOrNull { it.resolveActivity(packageManager) != null }
            ?: candidates.last()
        return PendingIntent.getActivity(
            this, 2, intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    private fun createNotification(): Notification {
        val openIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = if (!engineAlive) {
            accessibilitySettingsPendingIntent()
        } else {
            PendingIntent.getActivity(
                this, 0, openIntent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
        }

        val stopIntent = Intent(this, LockForegroundService::class.java).apply { action = ACTION_STOP }
        val stopPendingIntent = PendingIntent.getService(
            this, 1, stopIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(getString(if (engineAlive) R.string.koru_service_notification_title else R.string.koru_engine_off_title))
            .setContentText(getString(if (engineAlive) R.string.koru_service_notification_text else R.string.koru_engine_off_short))
            .setSmallIcon(R.drawable.ic_notification_koru)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setContentIntent(pendingIntent)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, getString(R.string.koru_service_action_stop), stopPendingIntent)
            .build()
    }
}
