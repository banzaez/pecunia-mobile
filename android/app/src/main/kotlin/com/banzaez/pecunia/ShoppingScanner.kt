package com.banzaez.pecunia

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.exifinterface.media.ExifInterface
import com.google.zxing.*
import com.google.zxing.common.HybridBinarizer
import com.googlecode.tesseract.android.TessBaseAPI
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors
import kotlin.math.max

class ShoppingScanner(private val context: Context) : MethodChannel.MethodCallHandler {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "barcode" && call.method != "receipt") {
            result.notImplemented()
            return
        }
        val bytes = extractBytes(call.arguments)
        if (bytes == null || bytes.isEmpty()) {
            result.error("INVALID_ARGS", "Expected image bytes (ByteArray or Map with 'bytes')", null)
            return
        }
        val maxDimension = if (call.method == "barcode") MAX_BARCODE_DIMENSION else MAX_RECEIPT_DIMENSION
        executor.execute {
            val text =
                runCatching {
                    val image = decode(bytes, maxDimension)
                    try {
                        if (call.method == "barcode") barcode(image) else receipt(image)
                    } finally {
                        image.recycle()
                    }
                }.onFailure { error ->
                    Log.w(TAG, "Failed to scan ${call.method}", error)
                }.getOrNull()
            mainHandler.post { result.success(text) }
        }
    }

    private fun extractBytes(arguments: Any?): ByteArray? = when (arguments) {
        is ByteArray -> arguments
        is Map<*, *> -> arguments["bytes"] as? ByteArray
        else -> null
    }

    private fun decode(bytes: ByteArray, maxDimension: Int): Bitmap {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        var sampleSize = 1
        val largest = max(bounds.outWidth, bounds.outHeight)
        while (largest / sampleSize > maxDimension) {
            sampleSize *= 2
        }

        val decodeOptions = BitmapFactory.Options().apply { inSampleSize = sampleSize }
        val original = requireNotNull(
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, decodeOptions)
        ) { "Unable to decode image bytes" }
        val angle =
            runCatching { bytes.inputStream().use { ExifInterface(it).rotationDegrees } }
                .getOrDefault(0)
        if (angle == 0) return original
        val matrix = Matrix().apply { postRotate(angle.toFloat()) }
        return Bitmap.createBitmap(original, 0, 0, original.width, original.height, matrix, true)
            .also { if (it !== original) original.recycle() }
    }

    private fun barcode(image: Bitmap): String {
        val w = image.width
        val h = image.height
        val pixels = IntArray(w * h)
        image.getPixels(pixels, 0, w, 0, 0, w, h)
        val bitmap = BinaryBitmap(HybridBinarizer(RGBLuminanceSource(w, h, pixels)))
        val formats =
                listOf(
                        BarcodeFormat.EAN_8,
                        BarcodeFormat.EAN_13,
                        BarcodeFormat.UPC_A,
                        BarcodeFormat.UPC_E,
                        BarcodeFormat.CODE_128
                )
        return MultiFormatReader()
                .decode(
                        bitmap,
                        mapOf(
                                DecodeHintType.TRY_HARDER to true,
                                DecodeHintType.POSSIBLE_FORMATS to formats
                        )
                )
                .text
    }

    @Synchronized
    private fun receipt(image: Bitmap): String {
        val root = File(context.cacheDir, "ocr").apply { mkdirs() }
        val dir = File(root, "tessdata").apply { mkdirs() }
        for (lang in listOf("eng", "rus", "ukr")) {
            val target = File(dir, "$lang.traineddata")
            if (!target.exists()) {
                val tmp = File(dir, "$lang.tmp")
                context.assets.open("tessdata/${target.name}").use { input ->
                    tmp.outputStream().use { input.copyTo(it) }
                }
                check(tmp.renameTo(target))
            }
        }
        val api = TessBaseAPI()
        try {
            check(api.init(root.absolutePath, "rus+ukr+eng"))
            api.setImage(image)
            return api.getUTF8Text()
        } finally {
            api.recycle()
        }
    }

    companion object {
        private const val TAG = "ShoppingScanner"
        private const val MAX_BARCODE_DIMENSION = 1600
        private const val MAX_RECEIPT_DIMENSION = 2200
    }
}
