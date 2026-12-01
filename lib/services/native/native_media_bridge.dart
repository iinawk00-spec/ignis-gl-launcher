import 'dart:async';
import 'package:flutter/services.dart';

import '../../models/media_state.dart';

class NativeMediaBridge {
  static const MethodChannel _ch = MethodChannel('ignis_gl_launcher/media');
  static const EventChannel _events = EventChannel('ignis_gl_launcher/media_events');

  static Future<bool> hasNotificationListenerPermission() async {
    try { return await _ch.invokeMethod<bool>('hasNotificationListenerPermission') ?? false; } catch (_) { return false; }
  }

  static Future<void> openNotificationListenerSettings() async {
    try { await _ch.invokeMethod('openNotificationListenerSettings'); } catch (_) {}
  }

  static Future<MediaState> getCurrentMediaState() async {
    try {
      final map = await _ch.invokeMethod<Map<dynamic, dynamic>>('getCurrentMediaState');
      if (map == null) return MediaState.empty;
      return MediaState.fromMap(map);
    } catch (_) {
      return const MediaState(statusMessage: 'Media bridge unavailable');
    }
  }

  static Stream<MediaState> events() {
    return _events.receiveBroadcastStream().map((e) {
      if (e is Map) return MediaState.fromMap(e);
      return MediaState.empty;
    }).handleError((_) {});
  }

  static Future<void> playPause() async { try { await _ch.invokeMethod('playPause'); } catch (_) {} }
  static Future<void> next() async { try { await _ch.invokeMethod('next'); } catch (_) {} }
  static Future<void> previous() async { try { await _ch.invokeMethod('previous'); } catch (_) {} }
  static Future<void> shuffle() async { try { await _ch.invokeMethod('shuffle'); } catch (_) {} }
  static Future<void> repeat() async { try { await _ch.invokeMethod('repeat'); } catch (_) {} }
  static Future<void> seekTo(int positionMs) async { try { await _ch.invokeMethod('seekTo', {'positionMs': positionMs}); } catch (_) {} }
}
