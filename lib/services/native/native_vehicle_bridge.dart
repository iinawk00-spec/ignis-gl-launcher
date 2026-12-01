import 'dart:async';
import 'package:flutter/services.dart';

import '../../models/vehicle_state.dart';

class NativeVehicleBridge {
  static const MethodChannel _ch = MethodChannel('ignis_gl_launcher/vehicle');
  static const EventChannel _events = EventChannel('ignis_gl_launcher/vehicle_events');

  static Future<VehicleState> getState() async {
    try {
      final map = await _ch.invokeMethod<Map<dynamic, dynamic>>('getState');
      if (map == null) return VehicleState.empty;
      return VehicleState.fromMap(map);
    } catch (_) {
      return const VehicleState(statusMessage: 'Vehicle bridge unavailable');
    }
  }

  static Future<bool> connectObd(String? deviceAddress) async {
    try { return await _ch.invokeMethod<bool>('connectObd', {'address': deviceAddress}) ?? false; } catch (_) { return false; }
  }

  static Future<void> disconnectObd() async { try { await _ch.invokeMethod('disconnectObd'); } catch (_) {} }

  static Future<void> requestReverseCameraHandoff() async {
    try { await _ch.invokeMethod('requestReverseCameraHandoff'); } catch (_) {}
  }

  static Stream<VehicleState> events() {
    return _events.receiveBroadcastStream().map((e) {
      if (e is Map) return VehicleState.fromMap(e);
      return VehicleState.empty;
    }).handleError((_) {});
  }
}
