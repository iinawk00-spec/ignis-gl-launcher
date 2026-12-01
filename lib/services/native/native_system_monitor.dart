import 'dart:async';
import 'package:flutter/services.dart';

import '../../models/telemetry_state.dart';

class NativeSystemMonitor {
  static const MethodChannel _ch = MethodChannel('ignis_gl_launcher/system_monitor');
  static const EventChannel _events = EventChannel('ignis_gl_launcher/system_monitor_events');

  static Future<TelemetryState> getSnapshot() async {
    try {
      final map = await _ch.invokeMethod<Map<dynamic, dynamic>>('getSnapshot');
      if (map == null) return TelemetryState.empty;
      return TelemetryState.fromMap(map);
    } catch (_) {
      return TelemetryState.empty;
    }
  }

  static Future<void> start(int intervalMs) async {
    try { await _ch.invokeMethod('start', {'intervalMs': intervalMs}); } catch (_) {}
  }

  static Future<void> stop() async { try { await _ch.invokeMethod('stop'); } catch (_) {} }

  static Future<void> updateInterval(int intervalMs) async {
    try { await _ch.invokeMethod('updateInterval', {'intervalMs': intervalMs}); } catch (_) {}
  }

  static Stream<TelemetryState> events() {
    return _events.receiveBroadcastStream().map((e) {
      if (e is Map) return TelemetryState.fromMap(e);
      return TelemetryState.empty;
    }).handleError((_) {});
  }
}
