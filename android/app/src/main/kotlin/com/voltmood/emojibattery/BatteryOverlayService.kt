package com.voltmood.emojibattery

import android.accessibilityservice.AccessibilityService
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import io.flutter.FlutterInjector
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class BatteryOverlayService : AccessibilityService() {

    companion object {
        const val PREFS_NAME = "voltmood_overlay"
        const val KEY_CONFIG_JSON = "config_json"

        @Volatile
        var instance: BatteryOverlayService? = null
            private set

        @Volatile
        var isRunning: Boolean = false
            private set

        fun refreshFromFlutter(context: Context) {
            val svc = instance ?: return
            svc.mainHandler.post { svc.applyConfigAndRender() }
        }
    }

    private var windowManager: WindowManager? = null
    private var rootView: FrameLayout? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var cachedStickerKey: String? = null
    private var cachedStickerBitmap: Bitmap? = null
    private var cachedBgKey: String? = null
    private var cachedBgStamp: Long = -1L
    private var cachedBgBitmap: Bitmap? = null

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            applyConfigAndRender()
        }
    }

    private val ticker = object : Runnable {
        override fun run() {
            applyConfigAndRender()
            mainHandler.postDelayed(this, 15_000L)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        isRunning = true
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager

        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_BATTERY_CHANGED)
            addAction(Intent.ACTION_TIME_TICK)
            addAction(Intent.ACTION_TIME_CHANGED)
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_AIRPLANE_MODE_CHANGED)
            addAction(AudioManager.RINGER_MODE_CHANGED_ACTION)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(receiver, filter)
        }
        NotifListenerService.onChanged = { mainHandler.post { applyConfigAndRender() } }
        applyConfigAndRender()
        mainHandler.postDelayed(ticker, 15_000L)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Intentionally unused: canRetrieveWindowContent is false.
    }

    override fun onInterrupt() {
        // No-op
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        applyConfigAndRender()
    }

    override fun onDestroy() {
        mainHandler.removeCallbacksAndMessages(null)
        NotifListenerService.onChanged = null
        try {
            unregisterReceiver(receiver)
        } catch (_: Throwable) {
        }
        removeOverlay()
        cachedStickerBitmap?.recycle()
        cachedStickerBitmap = null
        cachedBgBitmap?.recycle()
        cachedBgBitmap = null
        instance = null
        isRunning = false
        super.onDestroy()
    }

    private fun statusBarHeightPx(): Int {
        val resId = resources.getIdentifier("status_bar_height", "dimen", "android")
        return if (resId > 0) resources.getDimensionPixelSize(resId) else dp(28)
    }

    private fun dp(value: Int): Int =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value.toFloat(), resources.displayMetrics).toInt()

    private fun loadConfig(): JSONObject {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_CONFIG_JSON, null) ?: return JSONObject()
        return try {
            JSONObject(raw)
        } catch (_: Throwable) {
            JSONObject()
        }
    }

    private fun removeOverlay() {
        rootView?.let {
            try {
                windowManager?.removeView(it)
            } catch (_: Throwable) {
            }
        }
        rootView = null
    }

    private fun applyConfigAndRender() {
        val wm = windowManager ?: return
        val cfg = loadConfig()
        val enabled = cfg.optBoolean("enabled", false)
        if (!enabled) {
            removeOverlay()
            return
        }

        val heightDp = cfg.optInt("barHeightDp", 32).coerceIn(22, 64)
        val barHeight = maxOf(statusBarHeightPx(), dp(heightDp))
        val container = rootView ?: FrameLayout(this).also {
            val lp = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                barHeight,
                WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                PixelFormat.TRANSLUCENT,
            ).apply {
                gravity = Gravity.TOP or Gravity.START
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
                }
            }
            try {
                wm.addView(it, lp)
                rootView = it
            } catch (_: Throwable) {
                return
            }
        }

        // Update height if changed
        val lp = container.layoutParams as? WindowManager.LayoutParams
        if (lp != null && lp.height != barHeight) {
            lp.height = barHeight
            try {
                wm.updateViewLayout(container, lp)
            } catch (_: Throwable) {
            }
        }

        container.removeAllViews()

        // Background (custom photo if present and readable, otherwise gradient/solid color)
        val alpha = cfg.optDouble("bgAlpha", 0.92).toFloat().coerceIn(0f, 1f)
        val bgImagePath = if (cfg.isNull("bgImagePath")) "" else cfg.optString("bgImagePath", "")
        val bgBmp = if (bgImagePath.isNotEmpty()) loadBackgroundBitmap(bgImagePath, barHeight) else null
        if (bgBmp != null) {
            container.background = null
            val bgView = ImageView(this).apply {
                setImageBitmap(bgBmp)
                scaleType = ImageView.ScaleType.CENTER_CROP
                imageAlpha = (alpha * 255).toInt().coerceIn(0, 255)
            }
            container.addView(
                bgView,
                FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.MATCH_PARENT,
                    FrameLayout.LayoutParams.MATCH_PARENT,
                ),
            )
        } else {
            val bgStart = cfg.optLong("bgColor", 0xFF0E7C7BL).toInt()
            val bgEnd = cfg.optLong("bgEndColor", bgStart.toLong()).toInt()
            val useGrad = cfg.optBoolean("bgUseGradient", false)
            container.background = if (useGrad) {
                GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT, intArrayOf(bgStart, bgEnd)).apply {
                    this.alpha = (alpha * 255).toInt()
                }
            } else {
                GradientDrawable().apply {
                    setColor(bgStart)
                    this.alpha = (alpha * 255).toInt()
                }
            }
        }

        val snap = SysProbe.read(this)
        val padStart = dp(cfg.optInt("leftMarginDp", 14).coerceIn(0, 100))
        val padEnd = dp(cfg.optInt("rightMarginDp", 14).coerceIn(0, 100))

        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(padStart, 0, padEnd, 0)
        }
        container.addView(row, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT))

        // Left: Clock + Date + Notif badge
        if (cfg.optBoolean("clockOn", true)) {
            val clock24 = cfg.optBoolean("clock24", false)
            val dateOn = cfg.optBoolean("dateOn", false)
            val dateFmt = cfg.optString("dateFormat", "d MMM")
            val timeFmt = if (clock24) "HH:mm" else "h:mm"
            val now = Date()
            val timeStr = SimpleDateFormat(timeFmt, Locale.getDefault()).format(now)
            val clockText = if (dateOn) {
                val ds = SimpleDateFormat(dateFmt, Locale.getDefault()).format(now)
                "$timeStr  $ds"
            } else timeStr

            val tv = TextView(this).apply {
                text = clockText
                setTextColor(cfg.optLong("clockColor", 0xFFFFFFFFL).toInt())
                setTextSize(TypedValue.COMPLEX_UNIT_SP, cfg.optDouble("clockSizeSp", 12.0).toFloat().coerceIn(9f, 18f))
                typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            }
            row.addView(tv)
        }

        if (cfg.optBoolean("showNotifIcons", true) && snap.notifCount > 0) {
            val dot = TextView(this).apply {
                text = " • ${snap.notifCount}"
                setTextColor(cfg.optLong("sysIconColor", 0xFFFFFFFFL).toInt())
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 11f)
            }
            row.addView(dot)
        }

        // Spacer
        row.addView(View(this), LinearLayout.LayoutParams(0, 1, 1f))

        // Optional Center/Right Status Emoji
        if (cfg.optBoolean("emojiOn", false)) {
            val emoji = cfg.optString("emoji", "😊")
            val moodFollows = cfg.optBoolean("moodFollows", true)
            val shown = if (moodFollows) {
                when {
                    snap.charging -> "⚡"
                    snap.batteryPct >= 80 -> "😄"
                    snap.batteryPct >= 45 -> "😊"
                    snap.batteryPct >= 20 -> "😐"
                    else -> "😴"
                }
            } else emoji
            val eView = TextView(this).apply {
                text = shown
                setTextSize(TypedValue.COMPLEX_UNIT_SP, cfg.optDouble("emojiSizeSp", 14.0).toFloat().coerceIn(10f, 22f))
                setPadding(dp(4), 0, dp(4), 0)
            }
            row.addView(eView)
        }

        // Right: Status icons (text-crisp labels for lightweight native overlay)
        val iconColor = cfg.optLong("sysIconColor", 0xFFFFFFFFL).toInt()
        val iconSize = cfg.optDouble("sysIconSizeSp", 11.0).toFloat().coerceIn(8f, 16f)
        val indicators = mutableListOf<String>()
        if (snap.airplane) {
            indicators.add("✈")
        } else {
            if (cfg.optBoolean("showSignal", true) && snap.netType.isNotEmpty()) indicators.add(snap.netType)
            if (cfg.optBoolean("showWifi", true) && snap.wifiOn) indicators.add("WiFi")
        }
        if (cfg.optBoolean("showBluetooth", false) && snap.bluetoothOn) indicators.add("BT")
        if (cfg.optBoolean("showAlarm", false) && snap.alarmSet) indicators.add("⏰")
        if (cfg.optBoolean("showRinger", false) && snap.ringerMode == AudioManager.RINGER_MODE_VIBRATE) indicators.add("V")
        if (cfg.optBoolean("showHotspot", false) && snap.hotspotOn) indicators.add("HS")

        if (indicators.isNotEmpty()) {
            val sysTv = TextView(this).apply {
                text = indicators.joinToString("  ")
                setTextColor(iconColor)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, iconSize)
                typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
                setPadding(dp(4), 0, dp(6), 0)
            }
            row.addView(sysTv)
        }

        // Battery Sticker Image loaded from Flutter assets
        val stickerPath = cfg.optString("stickerAsset", "")
        if (stickerPath.isNotEmpty()) {
            val bmp = loadFlutterAssetBitmap(stickerPath)
            if (bmp != null) {
                val sz = dp(cfg.optInt("batterySizeDp", 24).coerceIn(16, 40))
                val iv = ImageView(this).apply {
                    setImageBitmap(bmp)
                    scaleType = ImageView.ScaleType.FIT_CENTER
                }
                row.addView(iv, LinearLayout.LayoutParams(sz, sz))
            }
        }

        // Percentage
        if (cfg.optBoolean("showPercent", true)) {
            val pctTv = TextView(this).apply {
                text = if (snap.charging) " ${snap.batteryPct}%⚡" else " ${snap.batteryPct}%"
                setTextColor(cfg.optLong("pctColor", 0xFFFFFFFFL).toInt())
                setTextSize(TypedValue.COMPLEX_UNIT_SP, cfg.optDouble("pctSizeSp", 12.0).toFloat().coerceIn(9f, 18f))
                typeface = Typeface.create("sans-serif-bold", Typeface.BOLD)
            }
            row.addView(pctTv)
        }

        // Placed custom stickers/emojis (up to 8)
        val stickers: JSONArray? = cfg.optJSONArray("stickers")
        if (stickers != null) {
            for (i in 0 until minOf(stickers.length(), 8)) {
                val st = stickers.optJSONObject(i) ?: continue
                val text = st.optString("emoji", "")
                if (text.isEmpty()) continue
                val xFrac = st.optDouble("x", 0.5).toFloat().coerceIn(0.05f, 0.95f)
                val sizeSp = st.optDouble("size", 16.0).toFloat().coerceIn(10f, 26f)
                val sView = TextView(this).apply {
                    this.text = text
                    setTextSize(TypedValue.COMPLEX_UNIT_SP, sizeSp)
                }
                val slp = FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.WRAP_CONTENT,
                    FrameLayout.LayoutParams.WRAP_CONTENT,
                ).apply {
                    gravity = Gravity.CENTER_VERTICAL or Gravity.START
                    leftMargin = (resources.displayMetrics.widthPixels * xFrac).toInt() - dp(10)
                }
                container.addView(sView, slp)
            }
        }
    }

    private fun loadBackgroundBitmap(path: String, targetHeightPx: Int): Bitmap? {
        val file = File(path)
        if (!file.exists() || !file.canRead()) return null
        val stamp = file.lastModified()
        if (cachedBgKey == path && cachedBgStamp == stamp && cachedBgBitmap?.isRecycled == false) {
            return cachedBgBitmap
        }
        return try {
            val targetWidth = maxOf(resources.displayMetrics.widthPixels, 480)
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(file.absolutePath, bounds)
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

            var sampleSize = 1
            while (bounds.outWidth / (sampleSize * 2) >= targetWidth &&
                bounds.outHeight / (sampleSize * 2) >= maxOf(targetHeightPx, 64)
            ) {
                sampleSize *= 2
            }

            val opts = BitmapFactory.Options().apply {
                inSampleSize = sampleSize
                inPreferredConfig = Bitmap.Config.RGB_565
            }
            val decoded = BitmapFactory.decodeFile(file.absolutePath, opts) ?: return null
            if (cachedBgBitmap != null && cachedBgBitmap != decoded && cachedBgBitmap?.isRecycled == false) {
                cachedBgBitmap?.recycle()
            }
            cachedBgKey = path
            cachedBgStamp = stamp
            cachedBgBitmap = decoded
            decoded
        } catch (_: Throwable) {
            null
        }
    }

    private fun loadFlutterAssetBitmap(assetPath: String): Bitmap? {
        if (cachedStickerKey == assetPath && cachedStickerBitmap?.isRecycled == false) {
            return cachedStickerBitmap
        }
        return try {
            val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(assetPath)
            assets.open(key).use { stream ->
                BitmapFactory.decodeStream(stream)?.also {
                    if (cachedStickerBitmap != null && cachedStickerBitmap != it && cachedStickerBitmap?.isRecycled == false) {
                        cachedStickerBitmap?.recycle()
                    }
                    cachedStickerKey = assetPath
                    cachedStickerBitmap = it
                }
            }
        } catch (_: Throwable) {
            try {
                val f = File(assetPath)
                if (f.exists()) BitmapFactory.decodeFile(f.absolutePath) else null
            } catch (_: Throwable) {
                null
            }
        }
    }
}
