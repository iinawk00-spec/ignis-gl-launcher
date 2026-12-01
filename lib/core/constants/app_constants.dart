class AppConstants {
  AppConstants._();

  static const String appName = 'IGNIS GL LAUNCHER';
  static const String author = 'Setyawan';
  static const String authorHandle = 'setyawkn';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';
  static const int minSdk = 24;

  // Wallpapers (supplied assets - replace placeholders with real files)
  static const String wallpaperLight = 'assets/wallpapers/1796089158714.jpg';
  static const String wallpaperLightAlt = 'assets/wallpapers/wallpaper_light.png';
  static const String wallpaperDark = 'assets/wallpapers/1796089125079.jpg';
  static const String wallpaperDarkAlt = 'assets/wallpapers/wallpaper_dark.png';

  // Reference images (for docs/design alignment only; not runtime UI)
  static const String ref78693 = 'assets/reference/78693.png';
  static const String ref78694 = 'assets/reference/78694.png';
  static const String refIgnis = 'assets/reference/ignis_gl_reference.png';

  // Layout reference design space (16:9 target)
  static const double designWidth = 1920;
  static const double designHeight = 1080;

  // Default dock
  static const List<String> defaultDockSlots = [
    'com.android.chrome', // Video slot default placeholder app? better use intent-like labels; use package or special id
    'com.google.android.youtube',
    'com.zlink.main', // ZLink common; may be not installed
    'com.google.android.apps.maps',
    '__apps__',
  ];

  // Special dock slot id
  static const String dockAppsSlotId = '__apps__';
  static const String dockEmptySlotId = '__empty__';

  // Polling intervals ms
  static const List<int> telemetryIntervalsMs = [1000, 3000, 5000, 10000];
  static const int defaultTelemetryIntervalMs = 3000;
  static const int lowSpecTelemetryIntervalMs = 5000;
}
