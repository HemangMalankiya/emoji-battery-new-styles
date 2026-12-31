package com.voltmood.emojibattery

import android.Manifest
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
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
import java.io.File
import java.io.FileOutputStream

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
                "persistBgImage" -> {
                    val sourcePath = call.argument<String>("sourcePath")
                    if (sourcePath.isNullOrBlank()) {
                        result.success(null)
                    } else {
                        result.success(persistBackgroundImage(sourcePath))
                    }
                }
                "clearBgImage" -> {
                    clearPersistedBackgroundImages()
                    result.success(true)
                }
                "openAccessibilitySettings" -> {
                    safeStart(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS), newTask = true)
                    result.success(true)
                }
                "openNotificationSettings" -> {
                    safeStart(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS), newTask = true)
                    result.success(true)
                }
                "requestPhoneState" -> {
                    if (!hasPhoneStatePermission()) {
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.READ_PHONE_STATE), 1001)
                    }
                    result.success(hasPhoneStatePermission())
                }
                "openBatteryOptimizationSettings" -> {
                    val opened = launchBatteryOptimizationPrompt()
                    result.success(opened)
                }
                "openAppInfo" -> {
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        data = Uri.parse("package:$packageName")
                    }
                    safeStart(intent, newTask = true)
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

    private fun launchBatteryOptimizationPrompt(): Boolean {
        // Already exempted: open the system list so the user can inspect/manage it cleanly.
        if (isIgnoringBatteryOptimizations()) {
            return safeStart(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS), newTask = true) ||
                safeStart(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        data = Uri.parse("package:$packageName")
                    },
                    newTask = true,
                )
        }

        // 1. Preferred direct system prompt (requires REQUEST_IGNORE_BATTERY_OPTIMIZATIONS in manifest).
        val directIntent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
            data = Uri.parse("package:$packageName")
        }
        if (directIntent.resolveActivity(packageManager) != null && safeStart(directIntent, newTask = false)) {
            return true
        }

        // 2. Fallback: global battery optimization settings list (works on stricter OEM ROMs).
        val listIntent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
        if (listIntent.resolveActivity(packageManager) != null && safeStart(listIntent, newTask = true)) {
            return true
        }

        // 3. Final fallback: app details screen where users can disable restrictions manually.
        val appInfoIntent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.parse("package:$packageName")
        }
        return safeStart(appInfoIntent, newTask = true)
    }

    private fun clearPersistedBackgroundImages() {
        try {
            filesDir.listFiles { _, name ->
                name.startsWith("status_bar_bg_") && name.endsWith(".jpg")
            }?.forEach { it.delete() }
        } catch (_: Throwable) {
        }
    }

    private fun persistBackgroundImage(sourcePath: String): String? {
        return try {
            val uri = if (sourcePath.startsWith("content://") || sourcePath.startsWith("file://")) {
                Uri.parse(sourcePath)
            } else {
                Uri.fromFile(File(sourcePath))
            }

            // Read bounds first to avoid OOM on large gallery photos.
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            openSourceStream(uri, sourcePath)?.use { BitmapFactory.decodeStream(it, null, bounds) }
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                return copyRawFallback(uri, sourcePath)
            }

            val maxDim = 1080
            var sampleSize = 1
            while (bounds.outWidth / (sampleSize * 2) >= maxDim || bounds.outHeight / (sampleSize * 2) >= maxDim) {
                sampleSize *= 2
            }

            val decodeOpts = BitmapFactory.Options().apply {
                inSampleSize = sampleSize
                inPreferredConfig = Bitmap.Config.ARGB_8888
            }
            var bmp = openSourceStream(uri, sourcePath)?.use { BitmapFactory.decodeStream(it, null, decodeOpts) }
                ?: return copyRawFallback(uri, sourcePath)

            // Apply EXIF orientation if available so rotated photos display upright.
            val rotation = readExifRotation(uri, sourcePath)
            if (rotation != 0f) {
                val matrix = Matrix().apply { postRotate(rotation) }
                val rotated = Bitmap.createBitmap(bmp, 0, 0, bmp.width, bmp.height, matrix, true)
                if (rotated != bmp) bmp.recycle()
                bmp = rotated
            }

            // Unique timestamped filename defeats stale Flutter Image.file & native caches.
            clearPersistedBackgroundImages()
            val outFile = File(filesDir, "status_bar_bg_${System.currentTimeMillis()}.jpg")
            FileOutputStream(outFile).use { fos ->
                bmp.compress(Bitmap.CompressFormat.JPEG, 88, fos)
            }
            bmp.recycle()
            outFile.absolutePath
        } catch (_: Throwable) {
            null
        }
    }

    private fun copyRawFallback(uri: Uri, sourcePath: String): String? {
        return try {
            clearPersistedBackgroundImages()
            val outFile = File(filesDir, "status_bar_bg_${System.currentTimeMillis()}.jpg")
            openSourceStream(uri, sourcePath)?.use { input ->
                FileOutputStream(outFile).use { output ->
                    input.copyTo(output)
                }
            } ?: return null
            if (outFile.length() > 0L) outFile.absolutePath else null
        } catch (_: Throwable) {
            null
        }
    }

    private fun openSourceStream(uri: Uri, sourcePath: String) =
        if (sourcePath.startsWith("content://")) {
            contentResolver.openInputStream(uri)
        } else {
            val path = if (sourcePath.startsWith("file://")) uri.path ?: sourcePath else sourcePath
            val file = File(path)
            if (file.exists()) file.inputStream() else contentResolver.openInputStream(uri)
        }

    private fun readExifRotation(uri: Uri, sourcePath: String): Float {
        return try {
            val exif = openSourceStream(uri, sourcePath)?.use { ExifInterface(it) } ?: return 0f
            when (exif.getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)) {
                ExifInterface.ORIENTATION_ROTATE_90 -> 90f
                ExifInterface.ORIENTATION_ROTATE_180 -> 180f
                ExifInterface.ORIENTATION_ROTATE_270 -> 270f
                else -> 0f
            }
        } catch (_: Throwable) {
            0f
        }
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

    private fun safeStart(intent: Intent, newTask: Boolean): Boolean {
        return try {
            if (newTask) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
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
