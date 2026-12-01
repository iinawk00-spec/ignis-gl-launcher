package com.setyawkn.ignis_gl_launcher

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Boot/ACC hook. Many head units restrict BOOT_COMPLETED auto-launch.
 * This receiver only attempts to start MainActivity when enabled by user config in app prefs.
 * Real behavior must be validated on target head unit firmware.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (action != Intent.ACTION_BOOT_COMPLETED && action != "android.intent.action.QUICKBOOT_POWERON") return
        try {
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val enabled = prefs.getBoolean("flutter.autoLaunchOnBoot", false)
            if (!enabled) return
            val launch = Intent(context, MainActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            }
            context.startActivity(launch)
        } catch (e: Exception) {
            Log.w("IgnisBootReceiver", "Auto-launch failed: ${e.message}")
        }
    }
}
