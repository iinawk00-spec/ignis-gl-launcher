package com.setyawkn.ignis_gl_launcher

import android.app.ActivityManager
import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.math.max

class SystemMonitorHandler(private val context: Context) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler, SensorEventListener {
    private val main = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var intervalMs: Long = 3000
    private var running = false
    private var lastTotal: Long? = null
    private var lastIdle: Long? = null
    private var ambientTempC: Double? = null

    private val ticker = object : Runnable {
        override fun run() {
            if (!running) return
            emit(getSnapshot())
            main.postDelayed(this, intervalMs)
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getSnapshot" -> result.success(getSnapshot())
            "start" -> { intervalMs = (call.argument<Number>("intervalMs") ?: 3000L).toLong().coerceAtLeast(1000L); start(); result.success(null) }
            "stop" -> { stop(); result.success(null) }
            "updateInterval" -> { intervalMs = (call.argument<Number>("intervalMs") ?: intervalMs).toLong().coerceAtLeast(1000L); result.success(null) }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { sink = events; start() }
    override fun onCancel(arguments: Any?) { sink = null }

    private fun start() {
        if (running) return
        running = true
        registerAmbientSensor()
        main.removeCallbacks(ticker)
        main.post(ticker)
    }

    private fun stop() {
        running = false
        main.removeCallbacks(ticker)
        unregisterAmbientSensor()
    }

    private fun emit(map: Map<String, Any?>) { main.post { sink?.success(map) } }

    private fun getSnapshot(): Map<String, Any?> {
        val cpu = readCpuPercent()
        val mem = readMemory()
        val storage = readStorage()
        val thermals = readThermals()
        return mapOf(
            "cpuPercent" to cpu,
            "ramPercent" to mem?.third,
            "ramUsedBytes" to mem?.first,
            "ramTotalBytes" to mem?.second,
            "storagePercent" to storage?.third,
            "storageUsedBytes" to storage?.first,
            "storageTotalBytes" to storage?.second,
            "outsideTempC" to ambientTempC,
            "outsideTempSource" to if (ambientTempC != null) "ambient_sensor" else "none",
            "headUnitTempC" to thermals["headUnit"],
            "cpuTempC" to thermals["cpu"],
            "batteryVoltage" to null,
            "engineCoolantTempC" to null
        )
    }

    private fun readCpuPercent(): Double? {
        return try {
            val line = File("/proc/stat").bufferedReader().use { it.readLine() } ?: return null
            val parts = line.trim().split(Regex("\\s+")).drop(1).mapNotNull { it.toLongOrNull() }
            if (parts.size < 4) return null
            val idle = parts[3] + (parts.getOrNull(4) ?: 0L)
            val total = parts.sum()
            val prevTotal = lastTotal
            val prevIdle = lastIdle
            lastTotal = total; lastIdle = idle
            if (prevTotal == null || prevIdle == null) return null
            val totalDiff = max(1L, total - prevTotal)
            val idleDiff = max(0L, idle - prevIdle)
            ((totalDiff - idleDiff).toDouble() / totalDiff.toDouble()) * 100.0
        } catch (_: Exception) { null }
    }

    private fun readMemory(): Triple<Long, Long, Double>? {
        return try {
            val am = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val mi = ActivityManager.MemoryInfo()
            am.getMemoryInfo(mi)
            val total = mi.totalMem
            val avail = mi.availMem
            val used = (total - avail).coerceAtLeast(0L)
            val pct = if (total > 0) used.toDouble() * 100.0 / total.toDouble() else null
            if (pct == null) null else Triple(used, total, pct)
        } catch (_: Exception) { null }
    }

    private fun readStorage(): Triple<Long, Long, Double>? {
        return try {
            val stat = StatFs(Environment.getDataDirectory().path)
            val total = stat.blockCountLong * stat.blockSizeLong
            val avail = stat.availableBlocksLong * stat.blockSizeLong
            val used = (total - avail).coerceAtLeast(0L)
            val pct = if (total > 0) used.toDouble() * 100.0 / total.toDouble() else 0.0
            Triple(used, total, pct)
        } catch (_: Exception) { null }
    }

    private fun readThermals(): Map<String, Double?> {
        var cpu: Double? = null
        var headUnit: Double? = null
        try {
            val dir = File("/sys/class/thermal")
            val zones = dir.listFiles()?.filter { it.name.startsWith("thermal_zone") } ?: emptyList()
            for (z in zones) {
                val type = try { File(z, "type").readText().trim().lowercase() } catch (_: Exception) { "" }
                val raw = try { File(z, "temp").readText().trim().toDoubleOrNull() } catch (_: Exception) { null } ?: continue
                val c = when {
                    raw > 1000 -> raw / 1000.0
                    raw > 200 -> raw / 10.0
                    else -> raw
                }
                if (c <= 0 || c > 130) continue
                if (cpu == null && (type.contains("cpu") || type.contains("soc") || type.contains("tsens") || type.contains("cluster"))) cpu = c
                if (headUnit == null && (type.contains("board") || type.contains("skin") || type.contains("ambient") || type.contains("ap") || type.contains("pcb"))) headUnit = c
                if (headUnit == null && cpu != null && !type.contains("cpu")) headUnit = c
            }
        } catch (_: Exception) {}
        return mapOf("cpu" to cpu, "headUnit" to headUnit)
    }

    private fun registerAmbientSensor() {
        try {
            val sm = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
            val s = sm.getDefaultSensor(Sensor.TYPE_AMBIENT_TEMPERATURE) ?: return
            sm.registerListener(this, s, SensorManager.SENSOR_DELAY_NORMAL)
        } catch (_: Exception) {}
    }

    private fun unregisterAmbientSensor() {
        try { (context.getSystemService(Context.SENSOR_SERVICE) as SensorManager).unregisterListener(this) } catch (_: Exception) {}
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event?.sensor?.type == Sensor.TYPE_AMBIENT_TEMPERATURE) {
            val v = event.values.firstOrNull()?.toDouble() ?: return
            // Only accept plausible physical ambient readings; do not fake.
            if (v in -40.0..85.0) ambientTempC = v
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    fun dispose() { stop() }
}
