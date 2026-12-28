package com.mugellisoftware.cantapp.page_scanner

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.graphics.RectF
import android.graphics.pdf.PdfDocument
import android.media.ExifInterface
import android.net.Uri
import android.os.Handler
import android.os.Looper
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.common.GoogleApiAvailability
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.util.UUID
import kotlin.concurrent.thread
import kotlin.math.max

/** The document scanner of Google Play services, which needs no camera permission from the app. */
class PageScannerPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener {

    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val main = Handler(Looper.getMainLooper())
    private var binding: ActivityPluginBinding? = null
    private var pending: MethodChannel.Result? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "cantapp/page_scanner").also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) =
        channel.setMethodCallHandler(null)

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        binding?.removeActivityResultListener(this)
        binding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isSupported" -> result.success(
                GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(context) == ConnectionResult.SUCCESS,
            )
            "scan" -> scan(result)
            "photosToPdf" -> photosToPdf((call.arguments as? List<*>).orEmpty().filterIsInstance<String>(), result)
            "readLines" -> readLines(call.argument<String>("path")!!, call.argument<Int>("turns") ?: 0, result)
            else -> result.notImplemented()
        }
    }

    private fun scan(result: MethodChannel.Result) {
        val activity = binding?.activity
        if (activity == null || pending != null) return result.error("failed", null, null)
        pending = result
        val options = GmsDocumentScannerOptions.Builder()
            .setGalleryImportAllowed(false)
            .setResultFormats(GmsDocumentScannerOptions.RESULT_FORMAT_PDF)
            .setScannerMode(GmsDocumentScannerOptions.SCANNER_MODE_FULL)
            .build()
        GmsDocumentScanning.getClient(options).getStartScanIntent(activity)
            .addOnSuccessListener { sender ->
                activity.startIntentSenderForResult(sender, REQUEST, null, 0, 0, 0)
            }
            .addOnFailureListener { take()?.error("failed", null, null) }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        val result = take() ?: return true
        val uri = GmsDocumentScanningResult.fromActivityResultIntent(data)?.pdf?.uri
        when {
            resultCode != Activity.RESULT_OK -> result.success(null)
            uri == null -> result.error("failed", null, null)
            else -> background(result) { target -> copy(uri, target) }
        }
        return true
    }

    private fun take(): MethodChannel.Result? = pending.also { pending = null }

    private fun copy(uri: Uri, target: File) {
        val input = checkNotNull(context.contentResolver.openInputStream(uri))
        input.use { source -> target.outputStream().use { source.copyTo(it) } }
    }

    /** The lines of an image that is turned clockwise by so many quarters. */
    private fun readLines(path: String, turns: Int, result: MethodChannel.Result) {
        thread {
            val image = runCatching { turned(checkNotNull(upright(path)), -90f * turns) }.getOrNull()
            main.post { if (image == null) result.error("failed", null, null) else readLines(image, result) }
        }
    }

    private fun readLines(image: Bitmap, result: MethodChannel.Result) {
        val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        recognizer.process(InputImage.fromBitmap(image, 0))
            .addOnSuccessListener { text ->
                val lines = text.textBlocks.flatMap { it.lines }.mapNotNull { line ->
                    line.cornerPoints?.let { corners ->
                        mapOf(
                            "corners" to corners.flatMap { listOf(it.x.toDouble(), it.y.toDouble()) },
                            "words" to line.elements.mapNotNull { word ->
                                word.boundingBox?.let {
                                    mapOf(
                                        "text" to word.text,
                                        "left" to it.left.toDouble(),
                                        "right" to it.right.toDouble(),
                                    )
                                }
                            },
                        )
                    }
                }
                result.success(
                    mapOf("width" to image.width.toDouble(), "height" to image.height.toDouble(), "lines" to lines),
                )
            }
            .addOnFailureListener { result.error("failed", null, null) }
            .addOnCompleteListener {
                recognizer.close()
                image.recycle()
            }
    }

    private fun photosToPdf(paths: List<String>, result: MethodChannel.Result) = background(result) { target ->
        val document = PdfDocument()
        try {
            var written = 0
            for (path in paths) {
                val photo = upright(path) ?: continue
                val height = PAGE_WIDTH * photo.height / photo.width
                written++
                val page = document.startPage(PdfDocument.PageInfo.Builder(PAGE_WIDTH, height, written).create())
                page.canvas.drawBitmap(photo, null, RectF(0f, 0f, PAGE_WIDTH.toFloat(), height.toFloat()), null)
                document.finishPage(page)
                photo.recycle()
            }
            check(written > 0)
            target.outputStream().use { document.writeTo(it) }
        } finally {
            document.close()
        }
    }

    /** The photo as it is meant to be seen, not larger than needed to read it. */
    private fun upright(path: String): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        val options = BitmapFactory.Options()
        while (max(bounds.outWidth, bounds.outHeight) / (options.inSampleSize.coerceAtLeast(1) * 2) >= MAX_SIDE) {
            options.inSampleSize = options.inSampleSize.coerceAtLeast(1) * 2
        }
        val photo = BitmapFactory.decodeFile(path, options) ?: return null
        val degrees = when (
            ExifInterface(path).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
        ) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> 0f
        }
        return turned(photo, degrees)
    }

    private fun turned(image: Bitmap, degrees: Float): Bitmap {
        if (degrees == 0f) return image
        val turn = Matrix().apply { postRotate(degrees) }
        return Bitmap.createBitmap(image, 0, 0, image.width, image.height, turn, true).also { image.recycle() }
    }

    private fun background(result: MethodChannel.Result, write: (File) -> Unit) {
        thread {
            val target = File(context.cacheDir, "scan_${UUID.randomUUID()}.pdf")
            val outcome = runCatching { write(target) }
            if (outcome.isFailure) target.delete()
            main.post {
                if (outcome.isSuccess) result.success(target.path) else result.error("failed", null, null)
            }
        }
    }

    private companion object {
        const val REQUEST = 0x5CA7
        const val PAGE_WIDTH = 595
        const val MAX_SIDE = 2400
    }
}
