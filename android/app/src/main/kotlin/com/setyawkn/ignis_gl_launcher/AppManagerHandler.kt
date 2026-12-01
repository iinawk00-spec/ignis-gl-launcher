package com.setyawkn.ignis_gl_launcher

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class AppManagerHandler(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getInstalledApps" -> result.success(getInstalledApps())
                "launchApp" -> result.success(launchApp(call.argument<String>("packageName")))
                "isAppInstalled" -> result.success(isAppInstalled(call.argument<String>("packageName")))
                "openAndroidSettings" -> { openAndroidSettings(call.argument<String>("action")); result.success(null) }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("APP_MANAGER_ERROR", e.message, null)
        }
    }

    private fun getInstalledApps(): List<Map<String, Any?>> {
        val pm = context.packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).addCategory(Intent.CATEGORY_LAUNCHER)
        val activities = pm.queryIntentActivities(intent, 0)
        return activities.mapNotNull { ri ->
            val pkg = ri.activityInfo?.packageName ?: return@mapNotNull null
            val label = ri.loadLabel(pm)?.toString() ?: pkg
            val icon = try { ri.loadIcon(pm) } catch (_: Exception) { null }
            mapOf(
                "packageName" to pkg,
                "label" to label,
                "iconBytes" to icon?.let { drawableToBytes(it) },
                "isLaunchable" to true
            )
        }.distinctBy { it["packageName"] }.sortedBy { (it["label"] as? String)?.lowercase() ?: "" }
    }

    private fun launchApp(packageName: String?): Boolean {
        if (packageName.isNullOrBlank()) return false
        return try {
            val intent = context.packageManager.getLaunchIntentForPackage(packageName)
                ?: Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER).setPackage(packageName)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            true
        } catch (_: Exception) { false }
    }

    private fun isAppInstalled(packageName: String?): Boolean {
        if (packageName.isNullOrBlank()) return false
        return try { context.packageManager.getPackageInfo(packageName, 0); true } catch (_: Exception) { false }
    }

    private fun openAndroidSettings(action: String?) {
        val intent = Intent(action ?: Settings.ACTION_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try { context.startActivity(intent) } catch (_: Exception) {
            try { context.startActivity(Intent(Settings.ACTION_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } catch (_: Exception) {}
        }
    }

    private fun drawableToBytes(drawable: Drawable): ByteArray {
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            drawable.bitmap
        } else {
            val w = maxOf(1, drawable.intrinsicWidth.takeIf { it > 0 } ?: 96)
            val h = maxOf(1, drawable.intrinsicHeight.takeIf { it > 0 } ?: 96)
            val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bmp
        }
        val scaled = if (bitmap.width > 128) Bitmap.createScaledBitmap(bitmap, 128, 128, true) else bitmap
        val stream = ByteArrayOutputStream()
        scaled.compress(Bitmap.CompressFormat.PNG, 100, stream)
        if (scaled !== bitmap) scaled.recycle()
        return stream.toByteArray()
    }
}
