import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/app_entry.dart';
import '../../models/dock_slot.dart';
import '../../models/media_state.dart';
import '../../models/telemetry_state.dart';
import '../../models/vehicle_state.dart';
import '../theme/app_theme.dart';
import '../constants/app_constants.dart';

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;
  bool _loaded = false;

  // Appearance
  AppThemeMode themeMode = AppThemeMode.dark;
  double glassOpacity = 0.18;
  double blurIntensity = 10.0;
  Color accentColor = AppTheme.defaultAccent;
  double fontScale = 1.0;
  double nightDimOpacity = 0.0; // 0..0.7
  bool lowSpecMode = false;

  // Home layout toggles
  bool showSpeedometer = true;
  bool showMusic = true;
  bool showSystemMonitor = true;
  bool showDock = true;
  bool showVehicle = true;
  bool showNotificationOverlay = true;

  // Speedometer
  String speedSource = 'gps'; // gps | obd
  String speedUnit = 'kmh'; // kmh | mph
  bool speedAnalog = false;
  int speedMaxScale = 180; // 120,180,240

  // Music
  String defaultMusicPlayer = 'auto'; // auto|spotify|youtube_music|musicolet|poweramp|package:...
  bool autoDetectMedia = true;
  bool showAlbumArt = true;
  bool showPlaybackControls = true;

  // System monitor
  bool showCpu = true;
  bool showRam = true;
  bool showStorage = true;
  bool showOutsideTemp = true;
  bool showHeadUnitTemp = true;
  bool showCpuTemp = false;
  String tempUnit = 'C'; // C|F
  int telemetryIntervalMs = AppConstants.defaultTelemetryIntervalMs;

  // General / vehicle
  String language = 'en';
  bool autoLaunchOnBoot = false;
  bool screenSaverEnabled = false;
  String vehicleName = 'Suzuki Ignis GL';
  String obdStatus = 'Not configured';
  bool reverseCameraHandoffEnabled = false;
  String reverseCameraPackage = '';

  // Dock
  List<DockSlot> dockSlots = DockSlot.defaults();
  List<String> favoritePackages = [];
  List<String> hiddenPackages = [];

  // Runtime (not persisted as live values except config)
  MediaState mediaState = MediaState.empty;
  TelemetryState telemetryState = TelemetryState.empty;
  VehicleState vehicleState = VehicleState.empty;
  double? gpsSpeedKmh;
  bool gpsHasFix = false;
  bool gpsPermissionGranted = false;
  String? gpsStatusMessage;
  List<AppEntry> installedApps = [];
  bool appsLoaded = false;
  DateTime? lastNotificationTime;
  String? lastNotificationSummary;
  bool bluetoothEnabled = false;
  bool wifiEnabled = false;

  bool get loaded => _loaded;

  AppThemeTokens resolveTokens(Brightness platformBrightness) {
    final mode = themeMode == AppThemeMode.automatic
        ? (platformBrightness == Brightness.dark ? AppThemeMode.dark : AppThemeMode.light)
        : themeMode;
    if (mode == AppThemeMode.dark) {
      return AppThemeTokens.dark(
        glassOpacity: glassOpacity,
        blurIntensity: blurIntensity,
        accent: accentColor,
        fontScale: fontScale,
        nightDimOpacity: nightDimOpacity,
        lowSpecMode: lowSpecMode,
      );
    }
    return AppThemeTokens.light(
      glassOpacity: glassOpacity,
      blurIntensity: blurIntensity,
      accent: accentColor,
      fontScale: fontScale,
      nightDimOpacity: nightDimOpacity,
      lowSpecMode: lowSpecMode,
    );
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;
    themeMode = _themeModeFrom(p.getString('themeMode')) ?? AppThemeMode.dark;
    glassOpacity = (p.getDouble('glassOpacity') ?? 0.18).clamp(0.08, 0.35);
    blurIntensity = (p.getDouble('blurIntensity') ?? 10.0).clamp(0.0, 20.0);
    accentColor = Color(p.getInt('accentColor') ?? AppTheme.defaultAccent.value);
    fontScale = (p.getDouble('fontScale') ?? 1.0).clamp(0.85, 1.35);
    nightDimOpacity = (p.getDouble('nightDimOpacity') ?? 0.0).clamp(0.0, 0.7);
    lowSpecMode = p.getBool('lowSpecMode') ?? false;

    showSpeedometer = p.getBool('showSpeedometer') ?? true;
    showMusic = p.getBool('showMusic') ?? true;
    showSystemMonitor = p.getBool('showSystemMonitor') ?? true;
    showDock = p.getBool('showDock') ?? true;
    showVehicle = p.getBool('showVehicle') ?? true;
    showNotificationOverlay = p.getBool('showNotificationOverlay') ?? true;

    speedSource = p.getString('speedSource') ?? 'gps';
    speedUnit = p.getString('speedUnit') ?? 'kmh';
    speedAnalog = p.getBool('speedAnalog') ?? false;
    speedMaxScale = p.getInt('speedMaxScale') ?? 180;

    defaultMusicPlayer = p.getString('defaultMusicPlayer') ?? 'auto';
    autoDetectMedia = p.getBool('autoDetectMedia') ?? true;
    showAlbumArt = p.getBool('showAlbumArt') ?? true;
    showPlaybackControls = p.getBool('showPlaybackControls') ?? true;

    showCpu = p.getBool('showCpu') ?? true;
    showRam = p.getBool('showRam') ?? true;
    showStorage = p.getBool('showStorage') ?? true;
    showOutsideTemp = p.getBool('showOutsideTemp') ?? true;
    showHeadUnitTemp = p.getBool('showHeadUnitTemp') ?? true;
    showCpuTemp = p.getBool('showCpuTemp') ?? false;
    tempUnit = p.getString('tempUnit') ?? 'C';
    telemetryIntervalMs = p.getInt('telemetryIntervalMs') ?? AppConstants.defaultTelemetryIntervalMs;
    if (!AppConstants.telemetryIntervalsMs.contains(telemetryIntervalMs)) {
      telemetryIntervalMs = AppConstants.defaultTelemetryIntervalMs;
    }

    language = p.getString('language') ?? 'en';
    autoLaunchOnBoot = p.getBool('autoLaunchOnBoot') ?? false;
    screenSaverEnabled = p.getBool('screenSaverEnabled') ?? false;
    vehicleName = p.getString('vehicleName') ?? 'Suzuki Ignis GL';
    obdStatus = p.getString('obdStatus') ?? 'Not configured';
    reverseCameraHandoffEnabled = p.getBool('reverseCameraHandoffEnabled') ?? false;
    reverseCameraPackage = p.getString('reverseCameraPackage') ?? '';

    favoritePackages = p.getStringList('favoritePackages') ?? [];
    hiddenPackages = p.getStringList('hiddenPackages') ?? [];
    dockSlots = _loadDockSlots(p.getString('dockSlots'));

    if (lowSpecMode && telemetryIntervalMs < 3000) {
      telemetryIntervalMs = AppConstants.lowSpecTelemetryIntervalMs;
    }

    _loaded = true;
    notifyListeners();
  }

  List<DockSlot> _loadDockSlots(String? raw) {
    if (raw == null || raw.isEmpty) return DockSlot.defaults();
    try {
      final list = (jsonDecode(raw) as List).cast<dynamic>();
      final slots = list.map((e) => DockSlot.fromMap((e as Map).cast<String, dynamic>())).toList();
      // Ensure 5 slots and last locked Apps slot.
      final defaults = DockSlot.defaults();
      if (slots.length != 5) return defaults;
      slots[4] = defaults[4];
      for (var i = 0; i < 4; i++) {
        slots[i] = DockSlot(
          id: defaults[i].id,
          packageName: slots[i].packageName,
          defaultLabel: defaults[i].defaultLabel,
          defaultIconKey: defaults[i].defaultIconKey,
          locked: false,
        );
      }
      return slots;
    } catch (_) {
      return DockSlot.defaults();
    }
  }

  Future<void> _saveDockSlots() async {
    await _prefs?.setString('dockSlots', jsonEncode(dockSlots.map((e) => e.toMap()).toList()));
  }

  Future<void> setThemeMode(AppThemeMode mode) async { themeMode = mode; await _prefs?.setString('themeMode', mode.name); notifyListeners(); }
  Future<void> setGlassOpacity(double v) async { glassOpacity = v.clamp(0.08, 0.35); await _prefs?.setDouble('glassOpacity', glassOpacity); notifyListeners(); }
  Future<void> setBlurIntensity(double v) async { blurIntensity = v.clamp(0.0, 20.0); await _prefs?.setDouble('blurIntensity', blurIntensity); notifyListeners(); }
  Future<void> setAccentColor(Color c) async { accentColor = c; await _prefs?.setInt('accentColor', c.value); notifyListeners(); }
  Future<void> setFontScale(double v) async { fontScale = v.clamp(0.85, 1.35); await _prefs?.setDouble('fontScale', fontScale); notifyListeners(); }
  Future<void> setNightDimOpacity(double v) async { nightDimOpacity = v.clamp(0.0, 0.7); await _prefs?.setDouble('nightDimOpacity', nightDimOpacity); notifyListeners(); }
  Future<void> setLowSpecMode(bool v) async {
    lowSpecMode = v;
    await _prefs?.setBool('lowSpecMode', v);
    if (v && telemetryIntervalMs < 3000) {
      await setTelemetryIntervalMs(AppConstants.lowSpecTelemetryIntervalMs);
      return;
    }
    notifyListeners();
  }

  Future<void> setShowSpeedometer(bool v) async { showSpeedometer = v; await _prefs?.setBool('showSpeedometer', v); notifyListeners(); }
  Future<void> setShowMusic(bool v) async { showMusic = v; await _prefs?.setBool('showMusic', v); notifyListeners(); }
  Future<void> setShowSystemMonitor(bool v) async { showSystemMonitor = v; await _prefs?.setBool('showSystemMonitor', v); notifyListeners(); }
  Future<void> setShowDock(bool v) async { showDock = v; await _prefs?.setBool('showDock', v); notifyListeners(); }
  Future<void> setShowVehicle(bool v) async { showVehicle = v; await _prefs?.setBool('showVehicle', v); notifyListeners(); }
  Future<void> setShowNotificationOverlay(bool v) async { showNotificationOverlay = v; await _prefs?.setBool('showNotificationOverlay', v); notifyListeners(); }

  Future<void> setSpeedSource(String v) async { speedSource = v; await _prefs?.setString('speedSource', v); notifyListeners(); }
  Future<void> setSpeedUnit(String v) async { speedUnit = v; await _prefs?.setString('speedUnit', v); notifyListeners(); }
  Future<void> setSpeedAnalog(bool v) async { speedAnalog = v; await _prefs?.setBool('speedAnalog', v); notifyListeners(); }
  Future<void> setSpeedMaxScale(int v) async { speedMaxScale = v; await _prefs?.setInt('speedMaxScale', v); notifyListeners(); }

  Future<void> setDefaultMusicPlayer(String v) async { defaultMusicPlayer = v; await _prefs?.setString('defaultMusicPlayer', v); notifyListeners(); }
  Future<void> setAutoDetectMedia(bool v) async { autoDetectMedia = v; await _prefs?.setBool('autoDetectMedia', v); notifyListeners(); }
  Future<void> setShowAlbumArt(bool v) async { showAlbumArt = v; await _prefs?.setBool('showAlbumArt', v); notifyListeners(); }
  Future<void> setShowPlaybackControls(bool v) async { showPlaybackControls = v; await _prefs?.setBool('showPlaybackControls', v); notifyListeners(); }

  Future<void> setShowCpu(bool v) async { showCpu = v; await _prefs?.setBool('showCpu', v); notifyListeners(); }
  Future<void> setShowRam(bool v) async { showRam = v; await _prefs?.setBool('showRam', v); notifyListeners(); }
  Future<void> setShowStorage(bool v) async { showStorage = v; await _prefs?.setBool('showStorage', v); notifyListeners(); }
  Future<void> setShowOutsideTemp(bool v) async { showOutsideTemp = v; await _prefs?.setBool('showOutsideTemp', v); notifyListeners(); }
  Future<void> setShowHeadUnitTemp(bool v) async { showHeadUnitTemp = v; await _prefs?.setBool('showHeadUnitTemp', v); notifyListeners(); }
  Future<void> setShowCpuTemp(bool v) async { showCpuTemp = v; await _prefs?.setBool('showCpuTemp', v); notifyListeners(); }
  Future<void> setTempUnit(String v) async { tempUnit = v; await _prefs?.setString('tempUnit', v); notifyListeners(); }
  Future<void> setTelemetryIntervalMs(int v) async { telemetryIntervalMs = v; await _prefs?.setInt('telemetryIntervalMs', v); notifyListeners(); }

  Future<void> setLanguage(String v) async { language = v; await _prefs?.setString('language', v); notifyListeners(); }
  Future<void> setAutoLaunchOnBoot(bool v) async { autoLaunchOnBoot = v; await _prefs?.setBool('autoLaunchOnBoot', v); notifyListeners(); }
  Future<void> setScreenSaverEnabled(bool v) async { screenSaverEnabled = v; await _prefs?.setBool('screenSaverEnabled', v); notifyListeners(); }
  Future<void> setVehicleName(String v) async { vehicleName = v; await _prefs?.setString('vehicleName', v); notifyListeners(); }
  Future<void> setObdStatus(String v) async { obdStatus = v; await _prefs?.setString('obdStatus', v); notifyListeners(); }
  Future<void> setReverseCameraHandoffEnabled(bool v) async { reverseCameraHandoffEnabled = v; await _prefs?.setBool('reverseCameraHandoffEnabled', v); notifyListeners(); }
  Future<void> setReverseCameraPackage(String v) async { reverseCameraPackage = v; await _prefs?.setString('reverseCameraPackage', v); notifyListeners(); }

  Future<void> setDockSlotPackage(int index, String? packageName) async {
    if (index < 0 || index >= dockSlots.length) return;
    if (dockSlots[index].locked) return;
    dockSlots[index] = dockSlots[index].copyWith(packageName: packageName, clearPackage: packageName == null || packageName.isEmpty);
    await _saveDockSlots();
    notifyListeners();
  }

  Future<void> reorderDockSlots(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex > 3 || newIndex < 0 || newIndex > 3) return;
    final item = dockSlots.removeAt(oldIndex);
    dockSlots.insert(newIndex, item);
    // Keep apps slot at end
    final apps = dockSlots.where((s) => s.locked).toList();
    final normal = dockSlots.where((s) => !s.locked).toList();
    dockSlots = [...normal.take(4), ...apps.take(1)];
    await _saveDockSlots();
    notifyListeners();
  }

  Future<void> resetDock() async {
    dockSlots = DockSlot.defaults();
    await _saveDockSlots();
    notifyListeners();
  }

  Future<void> toggleFavorite(String packageName) async {
    if (favoritePackages.contains(packageName)) {
      favoritePackages.remove(packageName);
    } else {
      favoritePackages.add(packageName);
    }
    await _prefs?.setStringList('favoritePackages', favoritePackages);
    notifyListeners();
  }

  Future<void> toggleHidden(String packageName) async {
    if (hiddenPackages.contains(packageName)) {
      hiddenPackages.remove(packageName);
    } else {
      hiddenPackages.add(packageName);
    }
    await _prefs?.setStringList('hiddenPackages', hiddenPackages);
    notifyListeners();
  }

  void updateMedia(MediaState state) { mediaState = state; notifyListeners(); }
  void updateTelemetry(TelemetryState state) { telemetryState = state; notifyListeners(); }
  void updateVehicle(VehicleState state) { vehicleState = state; notifyListeners(); }
  void updateGps({double? speedKmh, bool? hasFix, bool? permissionGranted, String? statusMessage, bool clearStatus = false}) {
    if (speedKmh != null || hasFix != null) gpsSpeedKmh = speedKmh;
    if (hasFix != null) gpsHasFix = hasFix;
    if (permissionGranted != null) gpsPermissionGranted = permissionGranted;
    gpsStatusMessage = clearStatus ? null : (statusMessage ?? gpsStatusMessage);
    notifyListeners();
  }
  void updateConnectivity({bool? bluetooth, bool? wifi}) {
    if (bluetooth != null) bluetoothEnabled = bluetooth;
    if (wifi != null) wifiEnabled = wifi;
    notifyListeners();
  }
  void updateNotification(String? summary) {
    lastNotificationSummary = summary;
    lastNotificationTime = DateTime.now();
    notifyListeners();
  }
  void setInstalledApps(List<AppEntry> apps) { installedApps = apps; appsLoaded = true; notifyListeners(); }

  AppEntry? findApp(String? packageName) {
    if (packageName == null || packageName.isEmpty) return null;
    try { return installedApps.firstWhere((a) => a.packageName == packageName); } catch (_) { return null; }
  }

  double? get activeSpeedKmh {
    if (speedSource == 'obd') return vehicleState.speedKmh;
    return gpsSpeedKmh;
  }

  String formatTemp(double? c) {
    if (c == null) return 'N/A';
    if (tempUnit == 'F') return '${(c * 9 / 5 + 32).toStringAsFixed(0)}°F';
    return '${c.toStringAsFixed(0)}°C';
  }

  Map<String, dynamic> exportConfig() {
    return {
      'version': 1,
      'app': AppConstants.appName,
      'themeMode': themeMode.name,
      'glassOpacity': glassOpacity,
      'blurIntensity': blurIntensity,
      'accentColor': accentColor.value,
      'fontScale': fontScale,
      'nightDimOpacity': nightDimOpacity,
      'lowSpecMode': lowSpecMode,
      'showSpeedometer': showSpeedometer,
      'showMusic': showMusic,
      'showSystemMonitor': showSystemMonitor,
      'showDock': showDock,
      'showVehicle': showVehicle,
      'showNotificationOverlay': showNotificationOverlay,
      'speedSource': speedSource,
      'speedUnit': speedUnit,
      'speedAnalog': speedAnalog,
      'speedMaxScale': speedMaxScale,
      'defaultMusicPlayer': defaultMusicPlayer,
      'autoDetectMedia': autoDetectMedia,
      'showAlbumArt': showAlbumArt,
      'showPlaybackControls': showPlaybackControls,
      'showCpu': showCpu,
      'showRam': showRam,
      'showStorage': showStorage,
      'showOutsideTemp': showOutsideTemp,
      'showHeadUnitTemp': showHeadUnitTemp,
      'showCpuTemp': showCpuTemp,
      'tempUnit': tempUnit,
      'telemetryIntervalMs': telemetryIntervalMs,
      'language': language,
      'autoLaunchOnBoot': autoLaunchOnBoot,
      'screenSaverEnabled': screenSaverEnabled,
      'vehicleName': vehicleName,
      'obdStatus': obdStatus,
      'reverseCameraHandoffEnabled': reverseCameraHandoffEnabled,
      'reverseCameraPackage': reverseCameraPackage,
      'dockSlots': dockSlots.map((e) => e.toMap()).toList(),
      'favoritePackages': favoritePackages,
      'hiddenPackages': hiddenPackages,
    };
  }

  Future<void> importConfig(Map<String, dynamic> map) async {
    final p = _prefs;
    if (p == null) return;
    Future<void> setBool(String k, bool def) async => p.setBool(k, (map[k] as bool?) ?? def);
    Future<void> setStr(String k, String def) async => p.setString(k, (map[k] as String?) ?? def);
    Future<void> setD(String k, double def) async => p.setDouble(k, ((map[k] as num?)?.toDouble()) ?? def);
    Future<void> setI(String k, int def) async => p.setInt(k, ((map[k] as num?)?.toInt()) ?? def);
    await setStr('themeMode', (map['themeMode'] as String?) ?? 'dark');
    await setD('glassOpacity', 0.18);
    await setD('blurIntensity', 10.0);
    await setI('accentColor', AppTheme.defaultAccent.value);
    await setD('fontScale', 1.0);
    await setD('nightDimOpacity', 0.0);
    await setBool('lowSpecMode', false);
    await setBool('showSpeedometer', true);
    await setBool('showMusic', true);
    await setBool('showSystemMonitor', true);
    await setBool('showDock', true);
    await setBool('showVehicle', true);
    await setBool('showNotificationOverlay', true);
    await setStr('speedSource', 'gps');
    await setStr('speedUnit', 'kmh');
    await setBool('speedAnalog', false);
    await setI('speedMaxScale', 180);
    await setStr('defaultMusicPlayer', 'auto');
    await setBool('autoDetectMedia', true);
    await setBool('showAlbumArt', true);
    await setBool('showPlaybackControls', true);
    await setBool('showCpu', true);
    await setBool('showRam', true);
    await setBool('showStorage', true);
    await setBool('showOutsideTemp', true);
    await setBool('showHeadUnitTemp', true);
    await setBool('showCpuTemp', false);
    await setStr('tempUnit', 'C');
    await setI('telemetryIntervalMs', AppConstants.defaultTelemetryIntervalMs);
    await setStr('language', 'en');
    await setBool('autoLaunchOnBoot', false);
    await setBool('screenSaverEnabled', false);
    await setStr('vehicleName', 'Suzuki Ignis GL');
    await setStr('obdStatus', 'Not configured');
    await setBool('reverseCameraHandoffEnabled', false);
    await setStr('reverseCameraPackage', '');
    final docks = map['dockSlots'];
    if (docks is List) {
      await p.setString('dockSlots', jsonEncode(docks));
    }
    await p.setStringList('favoritePackages', (map['favoritePackages'] as List?)?.map((e) => '$e').toList() ?? []);
    await p.setStringList('hiddenPackages', (map['hiddenPackages'] as List?)?.map((e) => '$e').toList() ?? []);
    await load();
  }

  Future<void> resetAll() async {
    await _prefs?.clear();
    await load();
  }

  static AppThemeMode? _themeModeFrom(String? v) {
    switch (v) {
      case 'light': return AppThemeMode.light;
      case 'dark': return AppThemeMode.dark;
      case 'automatic': return AppThemeMode.automatic;
    }
    return null;
  }
}
