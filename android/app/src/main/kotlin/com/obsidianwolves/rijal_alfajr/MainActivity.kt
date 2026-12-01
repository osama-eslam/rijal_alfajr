package com.obsidianwolves.rijal_alfajr

import android.app.AlarmManager
import android.app.KeyguardManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Small native bridge used by lib/services/system_channel.dart:
 * keep-screen-on, show over lock screen (alarm only) and deep links to the
 * right system settings pages for the "Alarm not ringing?" screen.
 */
class MainActivity : FlutterActivity() {
    private var player: MediaPlayer? = null
    private var channel: MethodChannel? = null

    private fun sendState(state: String) {
        runOnUiThread { channel?.invokeMethod("audioState", state) }
    }

    /** Streams one recitation (Quran reader double-tap). */
    private fun playUrl(url: String) {
        stopAsset()
        player = MediaPlayer().apply {
            setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build())
            setDataSource(url)
            setOnPreparedListener { it.start(); sendState("playing") }
            setOnCompletionListener { stopAsset(); sendState("done") }
            setOnErrorListener { _, _, _ -> stopAsset(); sendState("error"); true }
            prepareAsync()
        }
        sendState("loading")
    }

    /** Plays a Flutter asset (sound preview). The asset is copied to cache so compressed assets work too. */
    private fun playAsset(asset: String) {
        stopAsset()
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
        val out = java.io.File(cacheDir, "preview_" + asset.substringAfterLast('/'))
        if (!out.exists()) assets.open(key).use { input -> out.outputStream().use { input.copyTo(it) } }
        player = MediaPlayer().apply {
            setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
            setDataSource(out.absolutePath)
            setOnCompletionListener { stopAsset() }
            prepare()
            start()
        }
    }

    private fun stopAsset() {
        player?.let { try { it.stop() } catch (_: Exception) {}; it.release() }
        player = null
    }

    override fun onDestroy() {
        stopAsset()
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rijal_alfajr/system")
        channel = ch
        ch.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "playAsset" -> {
                        playAsset(call.arguments as String)
                        result.success(null)
                    }
                    "playUrl" -> {
                        playUrl(call.arguments as String)
                        result.success(null)
                    }
                    "stopAsset" -> {
                        stopAsset()
                        result.success(null)
                    }
                    "keepScreenOn" -> {
                        if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        result.success(null)
                    }
                    "showWhenLocked" -> {
                        val on = call.arguments == true
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                            setShowWhenLocked(on)
                            setTurnScreenOn(on)
                            if (on) {
                                val km = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
                                km.requestDismissKeyguard(this, null)
                            }
                        } else {
                            @Suppress("DEPRECATION")
                            val flags = WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
                            if (on) window.addFlags(flags) else window.clearFlags(flags)
                        }
                        result.success(null)
                    }
                    "openExactAlarmSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            open(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName")))
                        } else openAppDetails()
                        result.success(null)
                    }
                    "openBatterySettings" -> {
                        open(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                        result.success(null)
                    }
                    "openNotificationSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            open(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
                        } else openAppDetails()
                        result.success(null)
                    }
                    "openDndSettings" -> {
                        open(Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS))
                        result.success(null)
                    }
                    "openFullScreenIntentSettings" -> {
                        if (Build.VERSION.SDK_INT >= 34) {
                            open(Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, Uri.parse("package:$packageName")))
                        } else openAppDetails()
                        result.success(null)
                    }
                    "openAppSettings" -> {
                        openAppDetails()
                        result.success(null)
                    }
                    "interruptionFilter" -> {
                        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        result.success(if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) nm.currentInterruptionFilter else 1)
                    }
                    "canScheduleExact" -> {
                        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        result.success(if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) am.canScheduleExactAlarms() else true)
                    }
                    "canUseFullScreenIntent" -> {
                        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        result.success(if (Build.VERSION.SDK_INT >= 34) nm.canUseFullScreenIntent() else true)
                    }
                    "isIgnoringBattery" -> {
                        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                        result.success(pm.isIgnoringBatteryOptimizations(packageName))
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("system", e.message, null)
            }
        }
    }

    private fun open(intent: Intent) {
        try {
            startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        } catch (e: Exception) {
            openAppDetails()
        }
    }

    private fun openAppDetails() {
        startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
    }
}
