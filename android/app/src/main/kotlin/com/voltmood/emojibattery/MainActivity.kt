package com.voltmood.emojibattery

import android.Manifest
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.text.TextUtils
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val methodChannelName = "com.voltmood.emojibattery/native"
    private val eventChannelName = "com.voltmood.emojibattery/state"
    private var eventSink: EventChannel.EventSink? = null
    private var batteryReceiver: BroadcastReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "getStatus" -> {
                    result.success(
                        mapOf(
                            "accessibilityEnabled" to isAccessibilityEnabled(),
                            "overlayRunning" to BatteryOverlayService.isRunning,
                            "notificationEnabled" to isNotificationListenerEnabled(),
                            "phoneStateGranted" to hasPhoneStatePermission(),
                            "ignoringBatteryOptimizations" to isIgnoringBatteryOptimizations(),
                            "snapshot" to SysProbe.read(this).toMap(),
                        )
                    )
                }
                "saveConfig" -> {
                    val json = call.argument<String>("configJson") ?: "{}"
                    getSharedPreferences(BatteryOverlayService.PREFS_NAME, Context.MODE_PRIVATE)
                        .edit()
                        .putString(BatteryOverlayService.KEY_CONFIG_JSON, json)
                        .apply()
                    BatteryOverlayService.refreshFromFlutter(this)
                    result.success(true)
                }
                "openAccessibilitySettings" -> {
                    safeStart(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                    result.success(true)
                }
                "openNotificationSettings" -> {
                    safeStart(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                    result.success(true)
                }
                "requestPhoneState" -> {
                    if (!hasPhoneStatePermission()) {
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.READ_PHONE_STATE), 1001)
                    }
                    result.success(hasPhoneStatePermission())
                }
                "openBatteryOptimizationSettings" -> {
                    val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                        data = Uri.parse("package:$packageName")
                    }
                    if (!safeStart(intent)) {
                        safeStart(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                    }
                    result.success(true)
                }
                "openAppInfo" -> {
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        data = Uri.parse("package:$packageName")
                    }
                    safeStart(intent)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    emitSnapshot()
                    registerBatteryListener()
                }

                override fun onCancel(arguments: Any?) {
                    unregisterBatteryListener()
                    eventSink = null
                }
            }
        )
    }

    private fun emitSnapshot() {
        eventSink?.success(SysProbe.read(this).toMap())
    }

    private fun registerBatteryListener() {
        if (batteryReceiver != null) return
        val r = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                emitSnapshot()
            }
        }
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_BATTERY_CHANGED)
            addAction(Intent.ACTION_AIRPLANE_MODE_CHANGED)
            addAction(Intent.ACTION_TIME_TICK)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(r, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(r, filter)
        }
        batteryReceiver = r
    }

    private fun unregisterBatteryListener() {
        batteryReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: Throwable) {
            }
        }
        batteryReceiver = null
    }

    private fun safeStart(intent: Intent): Boolean {
        return try {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Throwable) {
            false
        }
    }

    private fun isAccessibilityEnabled(): Boolean {
        val expected = ComponentName(this, BatteryOverlayService::class.java).flattenToString()
        val enabled = Settings.Secure.getString(contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES) ?: return false
        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabled)
        while (splitter.hasNext()) {
            if (splitter.next().equals(expected, ignoreCase = true)) return true
        }
        return false
    }

    private fun isNotificationListenerEnabled(): Boolean {
        val flat = Settings.Secure.getString(contentResolver, "enabled_notification_listeners") ?: return false
        val expected = ComponentName(this, NotifListenerService::class.java).flattenToString()
        return flat.split(':').any { it.equals(expected, ignoreCase = true) }
    }

    private fun hasPhoneStatePermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.READ_PHONE_STATE) == PackageManager.PERMISSION_GRANTED

    private fun isIgnoringBatteryOptimizations(): Boolean {
        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return false
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    override fun onDestroy() {
        unregisterBatteryListener()
        super.onDestroy()
    }
}
