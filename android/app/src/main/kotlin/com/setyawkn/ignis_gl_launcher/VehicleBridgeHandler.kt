package com.setyawkn.ignis_gl_launcher

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Vehicle/OBD hook. Real OBD2 telemetry requires a supported Bluetooth OBD adapter,
 * head unit Bluetooth stack behavior, and vehicle-specific testing.
 * This implementation exposes honest status and safe handoff hooks; it does not fake data.
 */
class VehicleBridgeHandler(private val activity: Activity) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val context: Context = activity
    private val main = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var connected = false
    private var deviceName: String? = null
    private var statusMessage: String = "OBD2 not connected. Requires supported adapter and real head unit testing."

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getState" -> result.success(stateMap())
            "connectObd" -> connectObd(call.argument<String>("address"), result)
            "disconnectObd" -> { disconnectObd(); result.success(null) }
            "requestReverseCameraHandoff" -> { requestReverseCameraHandoff(result) }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { sink = events; emit() }
    override fun onCancel(arguments: Any?) { sink = null }

    private fun connectObd(address: String?, result: MethodChannel.Result) {
        // Android 12+ Bluetooth permissions guard.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val perms = arrayOf(Manifest.permission.BLUETOOTH_CONNECT, Manifest.permission.BLUETOOTH_SCAN)
            val missing = perms.filter { ContextCompat.checkSelfPermission(context, it) != PackageManager.PERMISSION_GRANTED }
            if (missing.isNotEmpty()) {
                ActivityCompat.requestPermissions(activity, missing.toTypedArray(), REQ_BT)
                statusMessage = "Bluetooth permission required for OBD2 hook."
                connected = false
                emit()
                result.success(false)
                return
            }
        }
        // Honest hook: full ELM327 protocol not implemented in this baseline.
        connected = false
        deviceName = address
        statusMessage = "OBD2 adapter hook unavailable in this build. Pair a supported ELM327 adapter and integrate firmware-specific OBD profile on target head unit."
        emit()
        result.success(false)
    }

    private fun disconnectObd() {
        connected = false
        deviceName = null
        statusMessage = "OBD2 not connected"
        emit()
    }

    private fun requestReverseCameraHandoff(result: MethodChannel.Result) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val enabled = prefs.getBoolean("flutter.reverseCameraHandoffEnabled", false)
        val pkg = prefs.getString("flutter.reverseCameraPackage", null)
        if (!enabled) {
            result.error("REVERSE_CAMERA_DISABLED", "Reverse camera handoff is disabled in settings.", null)
            return
        }
        try {
            if (!pkg.isNullOrBlank()) {
                val intent = context.packageManager.getLaunchIntentForPackage(pkg)
                if (intent != null) {
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    context.startActivity(intent)
                    result.success(null)
                    return
                }
            }
            // Generic hook intent; may not be supported by head unit.
            val intent = Intent("android.intent.action.REVERSE_CAMERA").addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            result.success(null)
        } catch (e: Exception) {
            result.error("REVERSE_CAMERA_UNAVAILABLE", "Reverse camera handoff not supported on this head unit: ${e.message}", null)
        }
    }

    private fun stateMap(): Map<String, Any?> = mapOf(
        "obdConnected" to connected,
        "obdDeviceName" to deviceName,
        "speedKmh" to null,
        "batteryVoltage" to null,
        "engineCoolantTempC" to null,
        "reverseCameraSupported" to false,
        "statusMessage" to statusMessage
    )

    private fun emit() { val map = stateMap(); main.post { sink?.success(map) } }

    fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (requestCode == REQ_BT) emit()
    }

    fun dispose() {}

    companion object { private const val REQ_BT = 2402 }
}
