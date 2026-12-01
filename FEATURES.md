# FEATURES

## Home Screen (Single Shared Responsive Layout)

- **Top area:** clean, no large header/permanent title. Compact status/notification overlay with time, Bluetooth, Wi-Fi, GPS, and quick status drawer.
- **SpeedometerWidget (left circular area):** large speed number, `km/h`/`mph`, GPS status, optional analog arc, configurable max scale (120/180/240). Shows `--` when unavailable. Supports GPS (`NativeSpeedBridge`) and OBD2 hook (`NativeVehicleBridge`).
- **MusicControlWidget (center glass panel):** album art/fallback, title, artist, interactive seek/progress, elapsed/total, Shuffle/Previous/Play-Pause/Next/Repeat. Reads active media via `NativeMediaBridge` (MediaSessionManager/MediaController). Handles missing Notification Listener permission with clear status.
- **VehicleWidget (right side):** preserves Suzuki Ignis GL wallpaper visibility; tap opens Vehicle & General settings.
- **SystemMonitorWidget (horizontal glass bar):** 5 canonical metrics - CPU %, RAM % + used/total, Storage % + used/total, Outside Temp (physical sensor only, else `N/A`), Head Unit Temp (thermal zone, else `N/A`). Optional CPU Temp metric. Refresh interval configurable.
- **DockWidget (bottom glass bar):** 5 slots. Defaults: Video, Music, ZLink, Maps, Apps. Slots 1-4 customizable/reorderable/clearable/resettable; slot 5 locked to Apps. Real app icons/labels via `NativeAppManager`; missing packages show Not Installed.

## App Drawer

- Lists installed launchable apps with real icons and names.
- Search, A-Z/Z-A sort, favorites, hide/unhide, All/Favorites/Hidden filter.
- Android Settings shortcut.
- Pick mode for dock assignment.

## Settings (Persisted Locally, Applied Immediately)

- **Appearance:** Light/Dark/Automatic, glass opacity, blur intensity, accent color, font scale, night dim overlay (0-70%), Low-Spec Mode.
- **Home Screen:** widget visibility toggles.
- **Music:** default player selection, auto-detect, album art, controls, permission status.
- **Speedometer:** GPS/OBD source, unit, analog toggle, max scale, permission status.
- **System Monitor:** metric visibility, temp unit, refresh interval (1000/3000/5000/10000 ms).
- **Dock:** assign/replace/reorder/clear/reset slots 1-4.
- **Vehicle & General:** vehicle name, boot/ACC hook toggle, screen saver option, OBD2 hooks/status, battery voltage/coolant hooks, reverse camera handoff hook, Android quick settings shortcuts, local JSON backup/import/reset.
- **About:** author, version, build/compatibility.

## Native/Head Unit Hooks

- `NativeMediaBridge`: NotificationListenerService + MediaSessionManager/MediaController.
- `NativeAppManager`: PackageManager query/launch/settings.
- `NativeSpeedBridge`: GPS LocationManager stream + runtime permission.
- `NativeSystemMonitor`: CPU/RAM/Storage/thermal/ambient sensor best-effort.
- `NativeVehicleBridge`: honest OBD2/reverse-camera hook status (firmware/adapter dependent).

## Low-Spec / Performance

- Low-Spec Mode disables blur, reduces glass overhead, and enforces conservative telemetry polling.
- BackdropFilter is skipped when blur sigma is 0.
- App icons are loaded once and cached in `AppState`.
- No fake polling/network requests.
