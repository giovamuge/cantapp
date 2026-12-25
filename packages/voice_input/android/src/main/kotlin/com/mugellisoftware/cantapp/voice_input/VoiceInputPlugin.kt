package com.mugellisoftware.cantapp.voice_input

import android.Manifest
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import kotlin.math.sqrt

/**
 * Microphone analysis for following a singer.
 *
 * Audio never leaves this class: AudioRecord reads 50 ms hops on its own
 * thread, each hop is reduced to its loudness (RMS) and zero-crossing rate,
 * and only those two numbers and a timestamp cross to Dart. Nothing is
 * recorded or stored.
 */
class VoiceInputPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler,
    PluginRegistry.RequestPermissionsResultListener {

    private lateinit var methods: MethodChannel
    private lateinit var frames: EventChannel
    private lateinit var words: EventChannel
    private val main = Handler(Looper.getMainLooper())
    private var activity: ActivityPluginBinding? = null
    private var sink: EventChannel.EventSink? = null
    private var pending: MethodChannel.Result? = null

    @Volatile private var running = false
    private var thread: Thread? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methods = MethodChannel(binding.binaryMessenger, "cantapp/voice").also { it.setMethodCallHandler(this) }
        frames = EventChannel(binding.binaryMessenger, "cantapp/voice/frames").also { it.setStreamHandler(this) }
        // The system recognizer wants the microphone for itself: here phrases
        // are told by their pauses, and no word is ever sent.
        words = EventChannel(binding.binaryMessenger, "cantapp/voice/words").also {
            it.setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) = Unit
                override fun onCancel(arguments: Any?) = Unit
            })
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        stop()
        methods.setMethodCallHandler(null)
        frames.setStreamHandler(null)
        words.setStreamHandler(null)
    }

    // Activity, for the permission request

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activity?.removeRequestPermissionsResultListener(this)
        activity = null
        stop()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start(result)
            "stop" -> {
                stop()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        stop()
    }

    private fun start(result: MethodChannel.Result) {
        if (running) return result.success("started")
        val host = activity?.activity ?: return result.success("unavailable")
        if (host.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            return result.success(startCapture())
        }
        if (pending != null) return result.success("unavailable")
        pending = result
        host.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pending ?: return true
        pending = null
        val granted = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        result.success(if (granted) startCapture() else "denied")
        return true
    }

    private fun startCapture(): String {
        val minBuffer = AudioRecord.getMinBufferSize(SAMPLE_RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_FLOAT)
        if (minBuffer <= 0) return "unavailable"
        // VOICE_RECOGNITION asks the device for a signal without automatic
        // gain control, which would flatten the pauses we look for.
        val record = try {
            AudioRecord(
                MediaRecorder.AudioSource.VOICE_RECOGNITION,
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_FLOAT,
                maxOf(minBuffer, HOP * 4 * 4),
            )
        } catch (e: SecurityException) {
            return "denied"
        }
        if (record.state != AudioRecord.STATE_INITIALIZED) {
            record.release()
            return "unavailable"
        }
        running = true
        thread = Thread({ capture(record) }, "cantapp-voice").apply {
            priority = Thread.MAX_PRIORITY
            start()
        }
        return "started"
    }

    private fun capture(record: AudioRecord) {
        val hop = FloatArray(HOP)
        try {
            record.startRecording()
            while (running) {
                val read = record.read(hop, 0, HOP, AudioRecord.READ_BLOCKING)
                if (read <= 1) continue
                var sum = 0.0
                var crossings = 0
                for (i in 0 until read) {
                    val s = hop[i]
                    sum += s * s
                    if (i > 0 && (s >= 0f) != (hop[i - 1] >= 0f)) crossings++
                }
                val frame = doubleArrayOf(
                    SystemClock.elapsedRealtimeNanos() / 1e9,
                    sqrt(sum / read),
                    crossings.toDouble() / read,
                )
                main.post { sink?.success(frame) }
            }
        } finally {
            record.stop()
            record.release()
        }
    }

    private fun stop() {
        running = false
        thread?.join(500)
        thread = null
    }

    private companion object {
        const val SAMPLE_RATE = 16_000
        const val HOP = 800 // 50 ms
        const val REQUEST_CODE = 0x766F
    }
}
