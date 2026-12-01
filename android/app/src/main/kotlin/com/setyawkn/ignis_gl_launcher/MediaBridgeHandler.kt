package com.setyawkn.ignis_gl_launcher

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.media.MediaMetadata
import android.media.session.MediaController
import android.media.session.MediaSession
import android.media.session.MediaSessionManager
import android.media.session.PlaybackState
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Base64
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MediaBridgeHandler(private val context: Context) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val main = Handler(Looper.getMainLooper())
    private var eventSink: EventChannel.EventSink? = null
    private var activeController: MediaController? = null
    private var shuffleOn = false
    private var repeatMode = 0
    private var sessionsListener: MediaSessionManager.OnActiveSessionsChangedListener? = null
    private val controllerCallback = object : MediaController.Callback() {
        override fun onPlaybackStateChanged(state: PlaybackState?) { pushState() }
        override fun onMetadataChanged(metadata: MediaMetadata?) { pushState() }
        override fun onSessionDestroyed() { pushState() }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "hasNotificationListenerPermission" -> result.success(hasPermission())
                "openNotificationListenerSettings" -> { openSettings(); result.success(null) }
                "getCurrentMediaState" -> result.success(getStateMap())
                "playPause" -> { playPause(); result.success(null) }
                "next" -> { activeController()?.transportControls?.skipToNext(); result.success(null) }
                "previous" -> { activeController()?.transportControls?.skipToPrevious(); result.success(null) }
                "shuffle" -> { toggleShuffle(); result.success(null) }
                "repeat" -> { toggleRepeat(); result.success(null) }
                "seekTo" -> { val pos = (call.argument<Number>("positionMs") ?: 0).toLong(); activeController()?.transportControls?.seekTo(pos); result.success(null) }
                else -> result.notImplemented()
            }
        } catch (e: SecurityException) {
            result.success(mapOf("permissionGranted" to false, "hasSession" to false, "statusMessage" to "Notification access needed for media controls"))
        } catch (e: Exception) {
            result.error("MEDIA_ERROR", e.message, null)
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        registerSessionsListener()
        pushState()
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        unregisterSessionsListener()
    }

    private fun hasPermission(): Boolean {
        val cn = ComponentName(context, IgnisNotificationListenerService::class.java)
        val flat = Settings.Secure.getString(context.contentResolver, "enabled_notification_listeners") ?: return false
        return flat.contains(cn.flattenToString()) || flat.contains(context.packageName)
    }

    private fun openSettings() {
        val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try { context.startActivity(intent) } catch (_: Exception) {}
    }

    private fun registerSessionsListener() {
        if (!hasPermission()) return
        try {
            val mgr = context.getSystemService(Context.MEDIA_SESSION_SERVICE) as MediaSessionManager
            val cn = ComponentName(context, IgnisNotificationListenerService::class.java)
            val listener = MediaSessionManager.OnActiveSessionsChangedListener { pushState() }
            sessionsListener = listener
            mgr.addOnActiveSessionsChangedListener(listener, cn, main)
        } catch (_: Exception) {}
    }

    private fun unregisterSessionsListener() {
        try {
            val mgr = context.getSystemService(Context.MEDIA_SESSION_SERVICE) as MediaSessionManager
            sessionsListener?.let { mgr.removeOnActiveSessionsChangedListener(it) }
        } catch (_: Exception) {}
        sessionsListener = null
        activeController?.unregisterCallback(controllerCallback)
        activeController = null
    }

    private fun activeController(): MediaController? {
        if (!hasPermission()) return null
        try {
            val mgr = context.getSystemService(Context.MEDIA_SESSION_SERVICE) as MediaSessionManager
            val cn = ComponentName(context, IgnisNotificationListenerService::class.java)
            val controllers = mgr.getActiveSessions(cn)
            val chosen = controllers.firstOrNull { it.playbackState?.state == PlaybackState.STATE_PLAYING } ?: controllers.firstOrNull()
            if (chosen?.packageName != activeController?.packageName || chosen?.sessionToken != activeController?.sessionToken) {
                activeController?.unregisterCallback(controllerCallback)
                activeController = chosen
                chosen?.registerCallback(controllerCallback, main)
            }
            return activeController
        } catch (_: SecurityException) { return null }
        catch (_: Exception) { return null }
    }

    private fun getStateMap(): Map<String, Any?> {
        val granted = hasPermission()
        if (!granted) {
            return mapOf("permissionGranted" to false, "hasSession" to false, "statusMessage" to "Notification access needed for media controls")
        }
        val c = activeController()
        if (c == null) {
            return mapOf("permissionGranted" to true, "hasSession" to false, "statusMessage" to "No active media session")
        }
        val meta = c.metadata
        val state = c.playbackState
        val playing = state?.state == PlaybackState.STATE_PLAYING
        val title = meta?.getString(MediaMetadata.METADATA_KEY_TITLE)
        val artist = meta?.getString(MediaMetadata.METADATA_KEY_ARTIST) ?: meta?.getString(MediaMetadata.METADATA_KEY_ALBUM_ARTIST)
        val art = meta?.getBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART) ?: meta?.getBitmap(MediaMetadata.METADATA_KEY_ART)
        val artB64 = art?.let { bmp ->
            val out = ByteArrayOutputStream()
            val scaled = if (bmp.width > 300) Bitmap.createScaledBitmap(bmp, 300, (bmp.height * 300f / bmp.width).toInt().coerceAtLeast(1), true) else bmp
            scaled.compress(Bitmap.CompressFormat.JPEG, 80, out)
            if (scaled !== bmp) scaled.recycle()
            Base64.encodeToString(out.toByteArray(), Base64.NO_WRAP)
        }
        val duration = meta?.getLong(MediaMetadata.METADATA_KEY_DURATION) ?: 0L
        val position = state?.position ?: 0L
        return mapOf(
            "permissionGranted" to true,
            "hasSession" to true,
            "packageName" to c.packageName,
            "title" to title,
            "artist" to artist,
            "albumArtBase64" to artB64,
            "positionMs" to position,
            "durationMs" to duration,
            "isPlaying" to playing,
            "statusMessage" to if (title.isNullOrBlank()) "Active session has no metadata" else null
        )
    }

    private fun pushState() {
        val map = getStateMap()
        main.post { eventSink?.success(map) }
    }

    private fun playPause() {
        val c = activeController() ?: return
        val playing = c.playbackState?.state == PlaybackState.STATE_PLAYING
        if (playing) c.transportControls.pause() else c.transportControls.play()
    }

    private fun toggleShuffle() {
        val c = activeController() ?: return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP) return
        shuffleOn = !shuffleOn
        c.transportControls.setShuffleMode(
            if (shuffleOn) MediaSession.SHUFFLE_MODE_ALL else MediaSession.SHUFFLE_MODE_NONE
        )
    }

    private fun toggleRepeat() {
        val c = activeController() ?: return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP) return
        repeatMode = (repeatMode + 1) % 3
        val next = when (repeatMode) {
            1 -> MediaSession.REPEAT_MODE_ALL
            2 -> MediaSession.REPEAT_MODE_ONE
            else -> MediaSession.REPEAT_MODE_NONE
        }
        c.transportControls.setRepeatMode(next)
    }

    fun dispose() { unregisterSessionsListener() }
}
