import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../services/native/native_app_manager.dart';
import '../services/native/native_media_bridge.dart';
import '../services/native/native_speed_bridge.dart';
import '../services/native/native_system_monitor.dart';
import '../services/native/native_vehicle_bridge.dart';
import '../widgets/dock_widget.dart';
import '../widgets/glass_panel_widget.dart';
import '../widgets/music_control_widget.dart';
import '../widgets/notification_widget.dart';
import '../widgets/speedometer_widget.dart';
import '../widgets/system_monitor_widget.dart';
import '../widgets/vehicle_widget.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  StreamSubscription? _mediaSub;
  StreamSubscription? _speedSub;
  StreamSubscription? _telemetrySub;
  StreamSubscription? _vehicleSub;
  Timer? _clockTimer;
  AppState? _app;
  int? _lastInterval;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) { if (mounted) setState(() {}); });
  }

  Future<void> _init() async {
    _app = context.read<AppState>();
    await _app!.load();
    await _refreshApps();
    await _initBridges();
  }

  Future<void> _refreshApps() async {
    final apps = await NativeAppManager.getInstalledApps();
    apps.sort((a,b)=>a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    _app?.setInstalledApps(apps);
  }

  Future<void> _initBridges() async {
    final app = _app!;
    // Media
    final perm = await NativeMediaBridge.hasNotificationListenerPermission();
    app.updateMedia(app.mediaState.copyWith(permissionGranted: perm, statusMessage: perm ? null : 'Notification access needed for media controls', clearStatus: perm));
    final media = await NativeMediaBridge.getCurrentMediaState();
    app.updateMedia(media.copyWith(permissionGranted: perm));
    _mediaSub = NativeMediaBridge.events().listen((s) => app.updateMedia(s.copyWith(permissionGranted: perm || s.permissionGranted)));
    // Speed
    await _initSpeed();
    // Telemetry
    final snap = await NativeSystemMonitor.getSnapshot();
    app.updateTelemetry(snap);
    await NativeSystemMonitor.start(app.telemetryIntervalMs);
    _telemetrySub = NativeSystemMonitor.events().listen(app.updateTelemetry);
    // Vehicle
    final v = await NativeVehicleBridge.getState();
    app.updateVehicle(v);
    _vehicleSub = NativeVehicleBridge.events().listen(app.updateVehicle);
  }

  Future<void> _initSpeed() async {
    final app = _app!;
    final granted = await NativeSpeedBridge.hasLocationPermission();
    if (!granted && app.speedSource == 'gps') {
      final req = await NativeSpeedBridge.requestLocationPermission();
      app.updateGps(permissionGranted: req, hasFix: false, statusMessage: req ? 'Waiting for GPS fix' : 'GPS permission needed');
    } else {
      app.updateGps(permissionGranted: granted, statusMessage: granted ? null : 'GPS permission needed', clearStatus: granted);
    }
    await NativeSpeedBridge.start();
    _speedSub?.cancel();
    _speedSub = NativeSpeedBridge.events().listen((s) {
      app.updateGps(speedKmh: s.speedKmh, hasFix: s.hasFix, permissionGranted: s.permissionGranted, statusMessage: s.status, clearStatus: s.status == null);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshApps();
      NativeMediaBridge.hasNotificationListenerPermission().then((p) {
        _app?.updateMedia(_app!.mediaState.copyWith(permissionGranted: p, statusMessage: p ? null : 'Notification access needed for media controls', clearStatus: p));
        NativeMediaBridge.getCurrentMediaState().then((m) => _app?.updateMedia(m.copyWith(permissionGranted: p)));
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mediaSub?.cancel();
    _speedSub?.cancel();
    _telemetrySub?.cancel();
    _vehicleSub?.cancel();
    _clockTimer?.cancel();
    NativeSpeedBridge.stop();
    NativeSystemMonitor.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, app, _) {
      final platformBrightness = MediaQuery.platformBrightnessOf(context);
      final tokens = app.resolveTokens(platformBrightness);
      final interval = app.lowSpecMode && app.telemetryIntervalMs < 3000 ? AppConstants.lowSpecTelemetryIntervalMs : app.telemetryIntervalMs;
      if (_lastInterval != interval) {
        _lastInterval = interval;
        NativeSystemMonitor.updateInterval(interval);
      }

      return Theme(
        data: AppTheme.materialTheme(tokens),
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Background wallpaper (inline, no extra widget) - overlay UI on top
              Positioned.fill(
                child: Image.asset(
                  tokens.wallpaperAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (_, __, ___) => Image.asset(
                    tokens.isDark ? 'assets/wallpapers/wallpaper_dark.png' : 'assets/wallpapers/wallpaper_light.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (_, __, ___) => Container(color: tokens.isDark ? const Color(0xFF111318) : const Color(0xFFE7EBF0)),
                  ),
                ),
              ),
              SafeArea(
                child: LayoutBuilder(builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  return Stack(
                    children: [
                      // Top-right compact notification/status overlay
                      if (app.showNotificationOverlay)
                        Positioned(
                          top: h * 0.02,
                          right: w * 0.02,
                          child: NotificationWidget(tokens: tokens),
                        ),
                      // Settings quick access (small, unobtrusive)
                      Positioned(
                        top: h * 0.02,
                        left: w * 0.02,
                        child: _SettingsButton(tokens: tokens),
                      ),
                      // A. Speedometer - left circular area
                      if (app.showSpeedometer)
                        Positioned(
                          left: w * 0.04,
                          top: h * 0.16,
                          width: w * 0.27,
                          height: h * 0.48,
                          child: GestureDetector(
                            onLongPress: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage(initialSection: 'speedometer'))),
                            child: SpeedometerWidget(tokens: tokens),
                          ),
                        ),
                      // B. Music control - center glass window
                      if (app.showMusic)
                        Positioned(
                          left: w * 0.345,
                          top: h * 0.14,
                          width: w * 0.34,
                          height: h * 0.34,
                          child: GlassPanelWidget(
                            tokens: tokens,
                            borderRadius: BorderRadius.circular(22),
                            child: MusicControlWidget(tokens: tokens),
                          ),
                        ),
                      // C. Vehicle area - right side, preserve car visibility
                      Positioned(
                        right: w * 0.03,
                        top: h * 0.12,
                        width: w * 0.25,
                        height: h * 0.45,
                        child: VehicleWidget(tokens: tokens),
                      ),
                      // D. System monitor - first horizontal glass panel
                      if (app.showSystemMonitor)
                        Positioned(
                          left: w * 0.04,
                          right: w * 0.04,
                          bottom: h * 0.145,
                          height: h * 0.12,
                          child: GlassPanelWidget(
                            tokens: tokens,
                            borderRadius: BorderRadius.circular(18),
                            child: SystemMonitorWidget(tokens: tokens),
                          ),
                        ),
                      // E. Dock - bottom horizontal glass panel
                      if (app.showDock)
                        Positioned(
                          left: w * 0.04,
                          right: w * 0.04,
                          bottom: h * 0.02,
                          height: h * 0.105,
                          child: GlassPanelWidget(
                            tokens: tokens,
                            borderRadius: BorderRadius.circular(18),
                            child: DockWidget(tokens: tokens),
                          ),
                        ),
                    ],
                  );
                }),
              ),
              if (tokens.nightDimOpacity > 0)
                IgnorePointer(child: Container(color: Colors.black.withOpacity(tokens.nightDimOpacity))),
            ],
          ),
        ),
      );
    });
  }
}

class _SettingsButton extends StatelessWidget {
  final AppThemeTokens tokens;
  const _SettingsButton({required this.tokens});
  @override
  Widget build(BuildContext context) {
    return GlassPanelWidget(
      tokens: tokens,
      borderRadius: BorderRadius.circular(12),
      child: IconButton(
        icon: Icon(Icons.settings, color: tokens.icon, size: 20),
        tooltip: 'Settings',
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage())),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      ),
    );
  }
}
