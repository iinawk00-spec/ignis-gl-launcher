package com.setyawkn.ignis_gl_launcher

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private lateinit var appManager: AppManagerHandler
    private lateinit var media: MediaBridgeHandler
    private lateinit var speed: SpeedBridgeHandler
    private lateinit var system: SystemMonitorHandler
    private lateinit var vehicle: VehicleBridgeHandler

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        appManager = AppManagerHandler(this)
        media = MediaBridgeHandler(this)
        speed = SpeedBridgeHandler(this)
        system = SystemMonitorHandler(this)
        vehicle = VehicleBridgeHandler(this)

        MethodChannel(messenger, "ignis_gl_launcher/app_manager").setMethodCallHandler(appManager)
        MethodChannel(messenger, "ignis_gl_launcher/media").setMethodCallHandler(media)
        MethodChannel(messenger, "ignis_gl_launcher/speed").setMethodCallHandler(speed)
        MethodChannel(messenger, "ignis_gl_launcher/system_monitor").setMethodCallHandler(system)
        MethodChannel(messenger, "ignis_gl_launcher/vehicle").setMethodCallHandler(vehicle)

        EventChannel(messenger, "ignis_gl_launcher/media_events").setStreamHandler(media)
        EventChannel(messenger, "ignis_gl_launcher/speed_events").setStreamHandler(speed)
        EventChannel(messenger, "ignis_gl_launcher/system_monitor_events").setStreamHandler(system)
        EventChannel(messenger, "ignis_gl_launcher/vehicle_events").setStreamHandler(vehicle)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (::speed.isInitialized) speed.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (::vehicle.isInitialized) vehicle.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onDestroy() {
        if (::media.isInitialized) media.dispose()
        if (::speed.isInitialized) speed.dispose()
        if (::system.isInitialized) system.dispose()
        if (::vehicle.isInitialized) vehicle.dispose()
        super.onDestroy()
    }
}
