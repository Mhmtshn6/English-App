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
