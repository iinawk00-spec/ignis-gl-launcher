import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import 'glass_panel_widget.dart';

class NotificationWidget extends StatelessWidget {
  final AppThemeTokens tokens;
  const NotificationWidget({super.key, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.showNotificationOverlay) return const SizedBox.shrink();
    final now = TimeOfDay.now();
    final time = MaterialLocalizations.of(context).formatTimeOfDay(now, alwaysUse24HourFormat: true);
    return GlassPanelWidget(
      tokens: tokens,
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(time, style: tokens.text(size: 14, weight: FontWeight.w700)),
          const SizedBox(width: 10),
          Icon(app.bluetoothEnabled ? Icons.bluetooth : Icons.bluetooth_disabled, size: 16, color: tokens.secondaryText),
          const SizedBox(width: 6),
          Icon(app.wifiEnabled ? Icons.wifi : Icons.wifi_off, size: 16, color: tokens.secondaryText),
          const SizedBox(width: 6),
          Icon(app.gpsHasFix ? Icons.gps_fixed : Icons.gps_not_fixed, size: 16, color: app.gpsHasFix ? tokens.accent : tokens.secondaryText),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _openQuickStatus(context, app, tokens),
            borderRadius: BorderRadius.circular(10),
            child: Icon(Icons.notifications_none, size: 18, color: tokens.icon),
          ),
        ],
      ),
    );
  }

  void _openQuickStatus(BuildContext context, AppState app, AppThemeTokens tokens) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: GlassPanelWidget(
          tokens: tokens,
          borderRadius: BorderRadius.circular(18),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quick Status', style: tokens.text(size: 18, weight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text('Bluetooth: ${app.bluetoothEnabled ? 'On' : 'Off/Unknown'}', style: tokens.text(size: 13, color: tokens.secondaryText)),
              Text('Wi-Fi: ${app.wifiEnabled ? 'On' : 'Off/Unknown'}', style: tokens.text(size: 13, color: tokens.secondaryText)),
              Text('GPS: ${app.gpsHasFix ? 'Fix acquired' : (app.gpsPermissionGranted ? 'No fix' : 'Permission needed')}', style: tokens.text(size: 13, color: tokens.secondaryText)),
              Text('Media: ${app.mediaState.hasTrack ? (app.mediaState.title ?? 'Active') : (app.mediaState.statusMessage ?? 'No active media')}', style: tokens.text(size: 13, color: tokens.secondaryText)),
              if (app.lastNotificationSummary != null)
                Text('Last notification: ${app.lastNotificationSummary}', style: tokens.text(size: 13, color: tokens.secondaryText)),
              const SizedBox(height: 8),
              Text('Compact status overlay. Full notification mirroring is not faked.', style: tokens.text(size: 11, color: tokens.secondaryText)),
            ],
          ),
        ),
      ),
    );
  }
}
