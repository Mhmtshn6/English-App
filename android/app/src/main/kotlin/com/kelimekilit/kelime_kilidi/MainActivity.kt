package com.kelimekilit.kelime_kilidi

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.content.FileProvider
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kelime_kilidi/lock")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "start" -> { LockCard.start(this); result.success(true) }
                        "stop" -> { LockCard.stop(this); result.success(true) }
                        "refresh" -> { LockCard.show(this); result.success(true) }
                        "appInfo" -> result.success(appInfo())
                        "updateDir" -> {
                            val d = File(cacheDir, "updates").apply { mkdirs() }
                            result.success(d.absolutePath)
                        }
                        "installApk" -> result.success(installApk(call.arguments as String))
                        "permissions" -> result.success(permissions())
                        "request" -> { request(call.arguments as? String ?: ""); result.success(true) }
                        "openTtsSettings" -> {
                            try {
                                startActivity(Intent("com.android.settings.TTS_SETTINGS")
                                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                            } catch (_: Exception) {
                                startActivity(Intent(Settings.ACTION_SETTINGS)
                                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                            }
                            result.success(true)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("lock", e.message, null)
                }
            }
    }

    override fun onResume() {
        super.onResume()
        // Bildirim kaydırılıp kapatıldıysa ya da izin yeni verildiyse geri koy.
        if (LockStore.isEnabled(this)) {
            try { LockCard.show(this) } catch (_: Exception) {}
        }
    }

    /** Yüklü sürüm. Bölünmüş APK'larda Flutter versionCode'a 1000 * ABI ekler; kalanı derleme numarası. */
    private fun appInfo(): Map<String, Any> {
        val info = packageManager.getPackageInfo(packageName, 0)
        val code = if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else {
            @Suppress("DEPRECATION") info.versionCode.toLong()
        }
        return mapOf("build" to (code % 1000).toInt(), "name" to (info.versionName ?: ""))
    }

    /**
     * İndirilen APK için Android'in kurulum ekranını açar. Kullanıcı "Yükle"ye basar;
     * imza aynı olduğundan veriler silinmez. İlk seferde "bilinmeyen uygulamaları
     * yükle" izni ayarı açılır ve "permission" döner.
     */
    private fun installApk(path: String): String {
        if (Build.VERSION.SDK_INT >= 26 && !packageManager.canRequestPackageInstalls()) {
            startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName")))
            return "permission"
        }
        val uri = FileProvider.getUriForFile(this, "$packageName.updates", File(path))
        startActivity(Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK))
        return "ok"
    }

    private fun permissions(): Map<String, Boolean> {
        val m = mutableMapOf<String, Boolean>()
        m["notifications"] = Build.VERSION.SDK_INT < 33 ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        return m
    }

    private fun request(what: String) {
        val pkg = Uri.parse("package:$packageName")
        when (what) {
            "notifications" -> if (Build.VERSION.SDK_INT >= 33) {
                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7)
            }
            else -> startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg))
        }
    }
}
