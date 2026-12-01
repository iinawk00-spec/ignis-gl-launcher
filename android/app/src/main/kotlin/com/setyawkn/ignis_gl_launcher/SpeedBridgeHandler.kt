package com.setyawkn.ignis_gl_launcher

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class SpeedBridgeHandler(private val activity: Activity) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler, LocationListener {
    private val context: Context = activity
    private val main = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var lastLocation: Location? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "hasLocationPermission" -> result.success(hasPermission())
            "requestLocationPermission" -> requestPermission(result)
            "start" -> { startUpdates(); result.success(null) }
            "stop" -> { stopUpdates(); result.success(null) }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { sink = events; startUpdates() }
    override fun onCancel(arguments: Any?) { sink = null }

    private fun hasPermission(): Boolean {
        val fine = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    private fun requestPermission(result: MethodChannel.Result) {
        if (hasPermission()) { result.success(true); return }
        pendingPermissionResult = result
        ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION), REQ_LOC)
    }

    fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (requestCode != REQ_LOC) return
        val granted = grantResults.isNotEmpty() && grantResults.any { it == PackageManager.PERMISSION_GRANTED }
        pendingPermissionResult?.success(granted)
        pendingPermissionResult = null
        emitCurrent(granted, lastLocation)
        if (granted) startUpdates()
    }

    private fun startUpdates() {
        if (!hasPermission()) {
            emitCurrent(false, null)
            return
        }
        try {
            val lm = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
            lm.removeUpdates(this)
            val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER).filter { lm.isProviderEnabled(it) }
            if (providers.isEmpty()) {
                emitMap(mapOf("speedKmh" to null, "hasFix" to false, "permissionGranted" to true, "status" to "No location provider enabled"))
                return
            }
            for (p in providers) {
                try { lm.requestLocationUpdates(p, 1000L, 0f, this, Looper.getMainLooper()) } catch (_: Exception) {}
            }
            val last = providers.firstNotNullOfOrNull { try { lm.getLastKnownLocation(it) } catch (_: Exception) { null } }
            if (last != null) onLocationChanged(last) else emitMap(mapOf("speedKmh" to null, "hasFix" to false, "permissionGranted" to true, "status" to "Waiting for GPS fix"))
        } catch (e: Exception) {
            emitMap(mapOf("speedKmh" to null, "hasFix" to false, "permissionGranted" to hasPermission(), "status" to "GPS unavailable: ${e.message}"))
        }
    }

    private fun stopUpdates() {
        try { (context.getSystemService(Context.LOCATION_SERVICE) as LocationManager).removeUpdates(this) } catch (_: Exception) {}
    }

    override fun onLocationChanged(location: Location) {
        lastLocation = location
        emitCurrent(hasPermission(), location)
    }

    private fun emitCurrent(granted: Boolean, loc: Location?) {
        if (!granted) {
            emitMap(mapOf("speedKmh" to null, "hasFix" to false, "permissionGranted" to false, "status" to "GPS permission needed"))
            return
        }
        if (loc == null) {
            emitMap(mapOf("speedKmh" to null, "hasFix" to false, "permissionGranted" to true, "status" to "Waiting for GPS fix"))
            return
        }
        val speedMs = if (loc.hasSpeed()) loc.speed else 0f
        val speedKmh = (speedMs * 3.6f).toDouble()
        val hasFix = loc.accuracy > 0
        emitMap(mapOf("speedKmh" to speedKmh, "hasFix" to hasFix, "permissionGranted" to true, "status" to null))
    }

    private fun emitMap(map: Map<String, Any?>) { main.post { sink?.success(map) } }

    @Deprecated("Deprecated in Java")
    override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
    override fun onProviderEnabled(provider: String) { startUpdates() }
    override fun onProviderDisabled(provider: String) { emitMap(mapOf("speedKmh" to null, "hasFix" to false, "permissionGranted" to hasPermission(), "status" to "Location provider disabled")) }

    fun dispose() { stopUpdates() }

    companion object { private const val REQ_LOC = 2401 }
}
