package com.voltmood.emojibattery

import android.Manifest
import android.annotation.SuppressLint
import android.app.AlarmManager
import android.app.NotificationManager
import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.media.AudioManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager
import android.os.BatteryManager
import android.os.Build
import android.provider.Settings
import android.telephony.TelephonyManager
import androidx.core.content.ContextCompat

data class SysSnapshot(
    val batteryPct: Int = 82,
    val charging: Boolean = false,
    val airplane: Boolean = false,
    val wifiOn: Boolean = true,
    val wifiLevel: Int = 3,
    val signalLevel: Int = 3,
    val netType: String = "5G",
    val bluetoothOn: Boolean = false,
    val ringerMode: Int = AudioManager.RINGER_MODE_NORMAL,
    val dndOn: Boolean = false,
    val alarmSet: Boolean = false,
    val hotspotOn: Boolean = false,
    val notifCount: Int = 0,
) {
    fun toMap(): Map<String, Any> = mapOf(
        "batteryPct" to batteryPct,
        "charging" to charging,
        "airplane" to airplane,
        "wifiOn" to wifiOn,
        "wifiLevel" to wifiLevel,
        "signalLevel" to signalLevel,
        "netType" to netType,
        "bluetoothOn" to bluetoothOn,
        "ringerMode" to ringerMode,
        "dndOn" to dndOn,
        "alarmSet" to alarmSet,
        "hotspotOn" to hotspotOn,
        "notifCount" to notifCount,
    )
}

object SysProbe {
    @Suppress("DEPRECATION")
    @SuppressLint("MissingPermission")
    fun read(context: Context): SysSnapshot {
        val ctx = context.applicationContext
        val batIntent = ctx.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = batIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, 82) ?: 82
        val scale = batIntent?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
        val status = batIntent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        val pct = if (scale > 0) ((level * 100f) / scale).toInt().coerceIn(0, 100) else 82
        val charging = status == BatteryManager.BATTERY_STATUS_CHARGING || status == BatteryManager.BATTERY_STATUS_FULL

        val airplane = try {
            Settings.Global.getInt(ctx.contentResolver, Settings.Global.AIRPLANE_MODE_ON, 0) != 0
        } catch (_: Throwable) {
            false
        }

        val wifi = ctx.getSystemService(Context.WIFI_SERVICE) as? WifiManager
        val wifiOn = try {
            wifi?.isWifiEnabled == true
        } catch (_: Throwable) {
            false
        }
        val wifiLevel = try {
            if (wifiOn && wifi != null) {
                val rssi = wifi.connectionInfo?.rssi ?: -70
                WifiManager.calculateSignalLevel(rssi, 5).coerceIn(0, 4)
            } else 0
        } catch (_: Throwable) {
            if (wifiOn) 3 else 0
        }

        val cm = ctx.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
        val hasPhoneState = ContextCompat.checkSelfPermission(ctx, Manifest.permission.READ_PHONE_STATE) == PackageManager.PERMISSION_GRANTED
        var netType = ""
        var signalLevel = if (airplane) 0 else 3
        try {
            val net = cm?.activeNetwork
            val caps = if (net != null) cm.getNetworkCapabilities(net) else null
            if (!airplane && caps != null && caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)) {
                val tm = ctx.getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
                if (hasPhoneState && tm != null) {
                    netType = netLabel(tm.dataNetworkType)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        signalLevel = (tm.signalStrength?.level ?: 3).coerceIn(0, 4)
                    }
                } else {
                    netType = "4G"
                }
            }
        } catch (_: Throwable) {
            // Leave safe defaults
        }

        val btOn = try {
            val bm = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
            bm?.adapter?.isEnabled == true
        } catch (_: Throwable) {
            false
        }

        val audio = ctx.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        val ringer = try {
            audio?.ringerMode ?: AudioManager.RINGER_MODE_NORMAL
        } catch (_: Throwable) {
            AudioManager.RINGER_MODE_NORMAL
        }

        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        val dnd = try {
            val filter = nm?.currentInterruptionFilter ?: NotificationManager.INTERRUPTION_FILTER_ALL
            filter != NotificationManager.INTERRUPTION_FILTER_ALL && filter != NotificationManager.INTERRUPTION_FILTER_UNKNOWN
        } catch (_: Throwable) {
            false
        }

        val am = ctx.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        val alarm = try {
            am?.nextAlarmClock != null
        } catch (_: Throwable) {
            false
        }

        val hotspot = try {
            if (wifi != null) {
                val method = wifi.javaClass.getDeclaredMethod("isWifiApEnabled")
                method.isAccessible = true
                method.invoke(wifi) as? Boolean ?: false
            } else false
        } catch (_: Throwable) {
            false
        }

        return SysSnapshot(
            batteryPct = pct,
            charging = charging,
            airplane = airplane,
            wifiOn = wifiOn,
            wifiLevel = wifiLevel,
            signalLevel = signalLevel,
            netType = netType,
            bluetoothOn = btOn,
            ringerMode = ringer,
            dndOn = dnd,
            alarmSet = alarm,
            hotspotOn = hotspot,
            notifCount = NotifListenerService.activeCount,
        )
    }

    @Suppress("DEPRECATION")
    private fun netLabel(type: Int): String = when (type) {
        TelephonyManager.NETWORK_TYPE_NR -> "5G"
        TelephonyManager.NETWORK_TYPE_LTE -> "4G"
        TelephonyManager.NETWORK_TYPE_HSPAP,
        TelephonyManager.NETWORK_TYPE_HSPA,
        TelephonyManager.NETWORK_TYPE_HSDPA,
        TelephonyManager.NETWORK_TYPE_HSUPA,
        TelephonyManager.NETWORK_TYPE_UMTS,
        TelephonyManager.NETWORK_TYPE_EVDO_0,
        TelephonyManager.NETWORK_TYPE_EVDO_A,
        TelephonyManager.NETWORK_TYPE_EVDO_B -> "3G"
        TelephonyManager.NETWORK_TYPE_EDGE,
        TelephonyManager.NETWORK_TYPE_GPRS,
        TelephonyManager.NETWORK_TYPE_CDMA -> "2G"
        else -> ""
    }
}
