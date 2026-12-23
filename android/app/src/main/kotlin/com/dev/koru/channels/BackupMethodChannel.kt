package com.dev.koru.channels

import android.app.Activity
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * `com.koru/backup` — salva e apre UN file scelto dall'utente col selettore di
 * sistema (Storage Access Framework): nessun permesso di archiviazione, e Koru
 * vede solo il file indicato. Il contenuto lo decide il Dart (`BackupRepository`).
 */
object BackupMethodChannel {
    private const val TAG = "BackupMethodChannel"
    private const val CHANNEL = "com.koru/backup"
    private const val REQ_SAVE = 4301
    private const val REQ_OPEN = 4302

    /// Un backup vero sta in pochi KB: oltre, è il file sbagliato.
    private const val MAX_BYTES = 5 * 1024 * 1024

    private var pendingResult: MethodChannel.Result? = null
    private var pendingContent: String? = null
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    fun register(flutterEngine: FlutterEngine, activity: Activity) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // → true se salvato, false se l'utente ha annullato.
                    "save" -> launch(
                        activity,
                        Intent(Intent.ACTION_CREATE_DOCUMENT)
                            .addCategory(Intent.CATEGORY_OPENABLE)
                            .setType("application/json")
                            .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")),
                        REQ_SAVE, call.argument<String>("content"), result,
                    )
                    // → il testo del file, null se l'utente ha annullato.
                    // Tipo generico: molti gestori di file non riconoscono il JSON
                    // e lo mostrerebbero in grigio.
                    "open" -> launch(
                        activity,
                        Intent(Intent.ACTION_OPEN_DOCUMENT)
                            .addCategory(Intent.CATEGORY_OPENABLE)
                            .setType("*/*"),
                        REQ_OPEN, null, result,
                    )
                    else -> result.notImplemented()
                }
            }
    }

    private fun launch(
        activity: Activity,
        intent: Intent,
        requestCode: Int,
        content: String?,
        result: MethodChannel.Result,
    ) {
        // Una richiesta rimasta appesa (Activity distrutta sotto il selettore)
        // va comunque chiusa, o il Dart l'aspetterebbe per sempre.
        pendingResult?.error("SUPERSEDED", null, null)
        pendingResult = result
        pendingContent = content
        try {
            activity.startActivityForResult(intent, requestCode)
        } catch (e: Exception) {
            pendingResult = null
            pendingContent = null
            result.error("NO_PICKER", e.message, null)
        }
    }

    /// Inoltrato da MainActivity. `true` se [requestCode] era di questo channel.
    fun onActivityResult(activity: Activity, requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQ_SAVE && requestCode != REQ_OPEN) return false
        val result = pendingResult ?: return true
        val content = pendingContent
        pendingResult = null
        pendingContent = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(if (requestCode == REQ_SAVE) false else null)
            return true
        }
        val resolver = activity.applicationContext.contentResolver
        io.execute {
            val outcome = runCatching<Any> {
                if (requestCode == REQ_SAVE) {
                    // "wt": senza troncare, sovrascrivere un backup più lungo
                    // lascerebbe in coda i resti del vecchio.
                    resolver.openOutputStream(uri, "wt")!!.use {
                        it.write(content.orEmpty().toByteArray())
                    }
                    true
                } else {
                    readText(resolver.openInputStream(uri)!!)
                }
            }
            main.post {
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = {
                        Log.w(TAG, "backup I/O fallito", it)
                        result.error("IO", it.message, null)
                    },
                )
            }
        }
        return true
    }

    internal fun readText(input: java.io.InputStream): String = input.use {
        val out = java.io.ByteArrayOutputStream()
        val buffer = ByteArray(16 * 1024)
        while (true) {
            val n = it.read(buffer)
            if (n < 0) break
            out.write(buffer, 0, n)
            require(out.size() <= MAX_BYTES) { "file troppo grande" }
        }
        out.toString("UTF-8")
    }
}
