import 'dart:typed_data';
import 'package:flutter/services.dart';

import '../../models/app_entry.dart';

class NativeAppManager {
  static const MethodChannel _ch = MethodChannel('ignis_gl_launcher/app_manager');

  static Future<List<AppEntry>> getInstalledApps() async {
    try {
      final raw = await _ch.invokeMethod<List<dynamic>>('getInstalledApps');
      if (raw == null) return [];
      return raw.map((e) {
        final m = (e as Map).cast<dynamic, dynamic>();
        final icon = m['iconBytes'];
        return AppEntry(
          packageName: (m['packageName'] ?? '').toString(),
          label: (m['label'] ?? m['packageName'] ?? 'App').toString(),
          iconBytes: icon is Uint8List ? icon : (icon is List<int> ? Uint8List.fromList(icon) : null),
          isLaunchable: m['isLaunchable'] as bool? ?? true,
        );
      }).where((e) => e.packageName.isNotEmpty).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<bool> launchApp(String packageName) async {
    try { return await _ch.invokeMethod<bool>('launchApp', {'packageName': packageName}) ?? false; } catch (_) { return false; }
  }

  static Future<bool> isAppInstalled(String packageName) async {
    try { return await _ch.invokeMethod<bool>('isAppInstalled', {'packageName': packageName}) ?? false; } catch (_) { return false; }
  }

  static Future<void> openAndroidSettings([String? action]) async {
    try { await _ch.invokeMethod('openAndroidSettings', {'action': action}); } catch (_) {}
  }
}
