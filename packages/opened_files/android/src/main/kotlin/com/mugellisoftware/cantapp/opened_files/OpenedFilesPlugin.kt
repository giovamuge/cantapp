package com.mugellisoftware.cantapp.opened_files

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.util.UUID
import kotlin.concurrent.thread

/** Hands over the files opened with the app. Those that come before Dart listens wait. */
class OpenedFilesPlugin :
    FlutterPlugin,
    ActivityAware,
    EventChannel.StreamHandler,
    PluginRegistry.NewIntentListener {

    private lateinit var channel: EventChannel
    private lateinit var context: Context
    private val main = Handler(Looper.getMainLooper())
    private var binding: ActivityPluginBinding? = null
    private var sink: EventChannel.EventSink? = null
    private val waiting = mutableListOf<String>()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = EventChannel(binding.binaryMessenger, "cantapp/opened_files").also { it.setStreamHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) = channel.setStreamHandler(null)

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addOnNewIntentListener(this)
        open(binding.activity.intent)
    }

    override fun onDetachedFromActivity() {
        binding?.removeOnNewIntentListener(this)
        binding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addOnNewIntentListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onNewIntent(intent: Intent): Boolean = open(intent)

    private fun open(intent: Intent?): Boolean {
        // Taken again from the recent apps, the intent is one already seen.
        if (intent == null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return false
        val uri = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> @Suppress("DEPRECATION") intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
            else -> null
        }
        // Only what another app hands over: a path could point at our own files.
        if (uri?.scheme != "content") return false
        thread {
            val path = runCatching { copy(uri) }.getOrNull() ?: return@thread
            main.post { sink?.success(path) ?: waiting.add(path) }
        }
        return true
    }

    /** A copy of the app's own, with the name the file had. */
    private fun copy(uri: Uri): String? {
        val name = context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
        val folder = File(context.cacheDir, UUID.randomUUID().toString()).apply { mkdirs() }
        // The name comes from the other app: never a path.
        val copy = File(folder, File(name ?: "file").name)
        val input = context.contentResolver.openInputStream(uri) ?: return null
        input.use { from -> copy.outputStream().use { from.copyTo(it) } }
        return copy.path
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        waiting.forEach(events::success)
        waiting.clear()
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }
}
