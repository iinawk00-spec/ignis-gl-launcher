# IGNIS GL LAUNCHER

**Author:** Setyawan (`setyawkn`)  
**Platform:** Flutter/Dart + Android Native (Kotlin)  
**Target:** Android Automotive Head Units (landscape 9"/10", 16:9 responsive)  
**Minimum Android:** Android 7.0 (API 24 / Nougat) and above  
**Vehicle context:** Suzuki Ignis GL (Silky Silver, European liquid glass / glassmorphism aesthetic)

IGNIS GL LAUNCHER is a lightweight, responsive Android automotive launcher designed for low/mid-spec head units. It uses a single shared responsive Home Screen layout for Light and Dark modes, driven by centralized theme tokens and `AppState`.

## Key Principles

- **Lightweight first:** lean widget trees, no unnecessary full-screen heavy blur, optional Low-Spec Mode.
- **API 24+ safety:** native features guard newer Android APIs with explicit SDK checks.
- **Data honesty:** no fake live speed, telemetry, or active media metadata. Unavailable data shows `--`, `N/A`, or clear status.
- **No cloud dependency:** local persistence only via `shared_preferences`; no paid APIs, no subscriptions, no unnecessary network requests.

## Project Structure

```text
ignis_gl_launcher/
  lib/
    core/
      constants/app_constants.dart
      state/app_state.dart
      theme/app_theme.dart
      utils/formatters.dart
    models/
      app_entry.dart
      dock_slot.dart
      media_state.dart
      telemetry_state.dart
      vehicle_state.dart
    pages/
      home_page.dart
      app_drawer_page.dart
      settings_page.dart
      settings_scaffold.dart
      music_settings_page.dart
      dock_settings_page.dart
      speedometer_settings_page.dart
      system_monitor_settings_page.dart
      vehicle_settings_page.dart
      about_page.dart
    services/native/
      native_app_manager.dart
      native_media_bridge.dart
      native_speed_bridge.dart
      native_system_monitor.dart
      native_vehicle_bridge.dart
    widgets/
      glass_panel_widget.dart
      speedometer_widget.dart
      music_control_widget.dart
      system_monitor_widget.dart
      dock_widget.dart
      vehicle_widget.dart
      notification_widget.dart
      settings_tile_widget.dart
    main.dart
  android/
    app/src/main/
      AndroidManifest.xml
      kotlin/com/setyawkn/ignis_gl_launcher/
        MainActivity.kt
        AppManagerHandler.kt
        MediaBridgeHandler.kt
        SpeedBridgeHandler.kt
        SystemMonitorHandler.kt
        VehicleBridgeHandler.kt
        IgnisNotificationListenerService.kt
        BootReceiver.kt
  assets/
    wallpapers/   # supplied wallpaper assets (replace placeholders)
    reference/    # supplied reference images (design alignment only)
  docs/ or root documentation files
```

## Quick Start

```bash
cd ignis_gl_launcher
flutter pub get
flutter analyze
flutter run
flutter build apk --release
```

See `BUILD_GUIDE.md` for details.

## Important Asset Note

The environment used to generate this project could not visually inspect the supplied image files (`78698.jpg`, `78697.jpg`, `78693.png`, `78694.png`, `ignis_gl_reference.png`) because the model does not support image input. Placeholder image files with the expected names were created so the project structure is complete. **Replace them with the real supplied assets before final visual validation.** See `ASSETS.md`.
