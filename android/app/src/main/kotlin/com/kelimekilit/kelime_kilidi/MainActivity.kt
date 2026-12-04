package com.kelimekilit.kelime_kilidi

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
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
                        "start" -> { LockService.start(this); result.success(true) }
                        "stop" -> { LockService.stop(this); result.success(true) }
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
        // Servis açık olmalıyken sistem tarafından öldürüldüyse yeniden başlat.
        if (LockStore.isEnabled(this)) {
            try { LockService.start(this) } catch (_: Exception) {}
        }
    }

    private fun permissions(): Map<String, Boolean> {
        val m = mutableMapOf<String, Boolean>()
        m["overlay"] = Build.VERSION.SDK_INT < 23 || Settings.canDrawOverlays(this)
        val pm = getSystemService(POWER_SERVICE) as PowerManager
        m["battery"] = Build.VERSION.SDK_INT < 23 || pm.isIgnoringBatteryOptimizations(packageName)
        m["notifications"] = Build.VERSION.SDK_INT < 33 ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        return m
    }

    private fun request(what: String) {
        val pkg = Uri.parse("package:$packageName")
        when (what) {
            "overlay" -> if (Build.VERSION.SDK_INT >= 23) {
                startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, pkg))
            }
            "battery" -> if (Build.VERSION.SDK_INT >= 23) {
                try {
                    startActivity(Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, pkg))
                } catch (_: Exception) {
                    startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                }
            }
            "notifications" -> if (Build.VERSION.SDK_INT >= 33) {
                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7)
            }
            else -> startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg))
        }
    }
}
