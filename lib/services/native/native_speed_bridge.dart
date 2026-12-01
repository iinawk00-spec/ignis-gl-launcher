import 'dart:async';
import 'package:flutter/services.dart';

class GpsSpeedSample {
  final double? speedKmh;
  final bool hasFix;
  final bool permissionGranted;
  final String? status;
  const GpsSpeedSample({this.speedKmh, required this.hasFix, required this.permissionGranted, this.status});

  factory GpsSpeedSample.fromMap(Map<dynamic, dynamic> m) => GpsSpeedSample(
    speedKmh: (m['speedKmh'] as num?)?.toDouble(),
    hasFix: m['hasFix'] as bool? ?? false,
    permissionGranted: m['permissionGranted'] as bool? ?? false,
    status: m['status'] as String?,
  );
}

class NativeSpeedBridge {
  static const MethodChannel _ch = MethodChannel('ignis_gl_launcher/speed');
  static const EventChannel _events = EventChannel('ignis_gl_launcher/speed_events');

  static Future<bool> hasLocationPermission() async {
    try { return await _ch.invokeMethod<bool>('hasLocationPermission') ?? false; } catch (_) { return false; }
  }

  static Future<bool> requestLocationPermission() async {
    try { return await _ch.invokeMethod<bool>('requestLocationPermission') ?? false; } catch (_) { return false; }
  }

  static Future<void> start() async { try { await _ch.invokeMethod('start'); } catch (_) {} }
  static Future<void> stop() async { try { await _ch.invokeMethod('stop'); } catch (_) {} }

  static Stream<GpsSpeedSample> events() {
    return _events.receiveBroadcastStream().map((e) {
      if (e is Map) return GpsSpeedSample.fromMap(e);
      return const GpsSpeedSample(hasFix: false, permissionGranted: false, status: 'Unavailable');
    }).handleError((_) {});
  }
}
