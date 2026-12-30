package com.telugupanchangam.panchangam

import android.os.Bundle
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "com.telugupanchangam.panchangam/ephemeris_asset"
    private val executor = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "extractAssetStreaming" -> {
                        val flutterAssetKey = call.argument<String>("assetKey")
                        val destPath = call.argument<String>("destPath")
                        val expectedSha256 = call.argument<String>("expectedSha256")
                        if (flutterAssetKey == null || destPath == null) {
                            result.error("INVALID_ARGS", "assetKey and destPath are required", null)
                            return@setMethodCallHandler
                        }
                        executor.execute {
                            try {
                                val sha = extractAssetStreaming(flutterAssetKey, destPath, expectedSha256)
                                runOnUiThread { result.success(sha) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("EXTRACT_FAILED", e.message ?: e.toString(), null)
                                }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Streams a Flutter asset directly from Android AssetManager into [destPath]
     * using a fixed 64 KB buffer while computing SHA-256 on the fly — never
     * allocating the 32.7 MB de440s.bsp kernel in RAM (Spike 0 Gate G5).
     */
    private fun extractAssetStreaming(
        flutterAssetKey: String,
        destPath: String,
        expectedSha256: String?,
    ): String {
        val destFile = File(destPath)
        destFile.parentFile?.mkdirs()

        // Fast-path: already extracted and verified.
        if (destFile.exists() && expectedSha256 != null) {
            val existing = sha256File(destFile)
            if (existing.equals(expectedSha256, ignoreCase = true)) {
                return existing
            }
        }

        val tmpFile = File("$destPath.tmp")
        val assetPath = "flutter_assets/$flutterAssetKey"
        val digest = MessageDigest.getInstance("SHA-256")
        val buffer = ByteArray(64 * 1024)

        assets.open(assetPath).use { input ->
            FileOutputStream(tmpFile).use { output ->
                while (true) {
                    val read = input.read(buffer)
                    if (read <= 0) break
                    digest.update(buffer, 0, read)
                    output.write(buffer, 0, read)
                }
                output.flush()
            }
        }

        val actualSha = digest.digest().joinToString("") { "%02x".format(it) }
        if (expectedSha256 != null && !actualSha.equals(expectedSha256, ignoreCase = true)) {
            tmpFile.delete()
            throw IllegalStateException(
                "DE440s SHA-256 mismatch: expected=$expectedSha256 actual=$actualSha"
            )
        }
        if (destFile.exists()) destFile.delete()
        if (!tmpFile.renameTo(destFile)) {
            throw IllegalStateException("Failed to atomically move $tmpFile to $destFile")
        }
        return actualSha
    }

    private fun sha256File(file: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        val buffer = ByteArray(64 * 1024)
        file.inputStream().use { input ->
            while (true) {
                val read = input.read(buffer)
                if (read <= 0) break
                digest.update(buffer, 0, read)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }
}
