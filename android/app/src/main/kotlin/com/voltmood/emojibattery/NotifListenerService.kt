package com.voltmood.emojibattery

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/**
 * Reads only the count of active notifications (never reads message text, titles, or extras).
 * Fully privacy-friendly and compliant with Play Store policies.
 */
class NotifListenerService : NotificationListenerService() {
    companion object {
        @Volatile
        var isConnected: Boolean = false
            private set

        @Volatile
        var activeCount: Int = 0
            private set

        var onChanged: (() -> Unit)? = null
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        isConnected = true
        refreshCount()
    }

    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        isConnected = false
        activeCount = 0
        onChanged?.invoke()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        refreshCount()
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        refreshCount()
    }

    private fun refreshCount() {
        activeCount = try {
            activeNotifications?.count { !it.isOngoing } ?: 0
        } catch (_: Throwable) {
            0
        }
        onChanged?.invoke()
    }
}
