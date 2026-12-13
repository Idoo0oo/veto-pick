package com.example.hello_app

import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "vetopick/apk_share"
        private const val APK_MIME_TYPE = "application/vnd.android.package-archive"
        private const val SHARED_APK_DIR = "shared_apk"
        private const val SHARED_APK_FILENAME = "VetoPick.apk"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "shareApk") {
                    val target = call.argument<String>("target") ?: "anywhere"
                    val caption = call.argument<String>("caption")
                        ?: "Cobain VetoPick — aplikasi anti-terserah!"
                    shareAppApk(target, caption, result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun shareAppApk(
        target: String,
        caption: String,
        result: MethodChannel.Result,
    ) {
        val mainHandler = Handler(Looper.getMainLooper())
        Thread {
            try {
                val sourceApk = File(applicationInfo.sourceDir)
                if (!sourceApk.exists()) {
                    mainHandler.post {
                        result.error("APK_NOT_FOUND", "File APK tidak ditemukan.", null)
                    }
                    return@Thread
                }

                val outDir = File(cacheDir, SHARED_APK_DIR)
                if (!outDir.exists()) {
                    outDir.mkdirs()
                }
                val outApk = File(outDir, SHARED_APK_FILENAME)
                val needsCopy = !outApk.exists() ||
                    outApk.length() != sourceApk.length() ||
                    outApk.lastModified() < sourceApk.lastModified()

                if (needsCopy) {
                    sourceApk.copyTo(outApk, overwrite = true)
                    outApk.setLastModified(sourceApk.lastModified())
                }

                val apkUri = FileProvider.getUriForFile(
                    this,
                    "$packageName.apkshare.fileprovider",
                    outApk,
                )

                val sendIntent = Intent(Intent.ACTION_SEND).apply {
                    type = APK_MIME_TYPE
                    putExtra(Intent.EXTRA_STREAM, apkUri)
                    putExtra(Intent.EXTRA_SUBJECT, SHARED_APK_FILENAME)
                    putExtra(Intent.EXTRA_TEXT, caption)
                    clipData = ClipData.newUri(contentResolver, SHARED_APK_FILENAME, apkUri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }

                mainHandler.post {
                    try {
                        if (target == "whatsapp") {
                            val waPackage = resolveWhatsAppPackage()
                            if (waPackage != null) {
                                sendIntent.setPackage(waPackage)
                                startActivity(sendIntent)
                                result.success("whatsapp")
                                return@post
                            }
                            launchChooser(sendIntent, apkUri)
                            result.success("chooser_fallback")
                            return@post
                        }

                        launchChooser(sendIntent, apkUri)
                        result.success("chooser")
                    } catch (e: Exception) {
                        result.error("SHARE_FAILED", e.message, null)
                    }
                }
            } catch (e: Exception) {
                mainHandler.post {
                    result.error("COPY_FAILED", e.message, null)
                }
            }
        }.start()
    }

    private fun launchChooser(sendIntent: Intent, apkUri: android.net.Uri) {
        val chooser = Intent.createChooser(sendIntent, "Bagikan APK VetoPick").apply {
            clipData = ClipData.newUri(contentResolver, SHARED_APK_FILENAME, apkUri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(chooser)
    }

    private fun resolveWhatsAppPackage(): String? {
        val candidates = listOf("com.whatsapp", "com.whatsapp.w4b")
        for (pkg in candidates) {
            if (isPackageInstalled(pkg)) {
                return pkg
            }
        }
        return null
    }

    private fun isPackageInstalled(pkg: String): Boolean {
        return try {
            packageManager.getPackageInfo(pkg, 0)
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }
}
