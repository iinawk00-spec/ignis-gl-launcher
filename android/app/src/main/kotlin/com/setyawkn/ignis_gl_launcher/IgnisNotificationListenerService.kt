package com.setyawkn.ignis_gl_launcher

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/**
 * Notification listener used for MediaSessionManager access. User must grant permission manually.
 * No notification content is faked or stored beyond active media metadata retrieval.
 */
class IgnisNotificationListenerService : NotificationListenerService() {
    override fun onListenerConnected() {
        super.onListenerConnected()
        instance = this
    }

    override fun onListenerDisconnected() {
        instance = null
        super.onListenerDisconnected()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) { /* no-op; media reads active sessions */ }
    override fun onNotificationRemoved(sbn: StatusBarNotification?) { /* no-op */ }

    companion object {
        @Volatile var instance: IgnisNotificationListenerService? = null
    }
}
