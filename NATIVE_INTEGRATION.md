# NATIVE INTEGRATION

## Flutter Channels

| Bridge | MethodChannel | EventChannel | Purpose |
|---|---|---|---|
| `NativeAppManager` | `ignis_gl_launcher/app_manager` | - | Installed apps, icons, launch, Android settings |
| `NativeMediaBridge` | `ignis_gl_launcher/media` | `ignis_gl_launcher/media_events` | MediaSession metadata/controls, notification listener permission |
| `NativeSpeedBridge` | `ignis_gl_launcher/speed` | `ignis_gl_launcher/speed_events` | GPS permission, location/speed stream |
| `NativeSystemMonitor` | `ignis_gl_launcher/system_monitor` | `ignis_gl_launcher/system_monitor_events` | CPU/RAM/Storage/thermal/ambient snapshot & polling |
| `NativeVehicleBridge` | `ignis_gl_launcher/vehicle` | `ignis_gl_launcher/vehicle_events` | OBD2/reverse camera hooks, honest status |

## Kotlin Components

- `MainActivity.kt`: registers all channels and dispatches permission results.
- `AppManagerHandler.kt`: queries launchable apps via `PackageManager`, converts icons to PNG bytes, launches packages, opens settings.
- `MediaBridgeHandler.kt`: checks Notification Listener access, reads active sessions via `MediaSessionManager.getActiveSessions(ComponentName)`, exposes metadata/playback, sends transport controls.
- `IgnisNotificationListenerService.kt`: required component for MediaSessionManager access.
- `SpeedBridgeHandler.kt`: requests location permission, subscribes to `LocationManager`, emits speed/fix/status.
- `SystemMonitorHandler.kt`: reads `/proc/stat`, `ActivityManager.MemoryInfo`, `StatFs`, thermal zone sysfs, and optional ambient temperature sensor.
- `VehicleBridgeHandler.kt`: honest OBD2/reverse-camera hook. No fake telemetry. Real ELM327 protocol integration requires adapter/firmware-specific testing.
- `BootReceiver.kt`: boot/ACC hook; only starts launcher if user enabled auto-launch preference. Firmware-dependent.

## Data Honesty

- GPS speed shows `--` / status when no permission/fix.
- Media shows clear permission/no-session status; no fake track metadata.
- Outside temperature only from physical ambient sensor if available; otherwise `N/A`.
- Head unit/CPU temps only from readable thermal nodes; otherwise `N/A`.
- OBD2 battery/coolant/speed are hooks and report unavailable unless a real supported integration is present.

## Extensibility

- Add real OBD2 ELM327/Bluetooth stack in `VehicleBridgeHandler` with explicit device selection and protocol parsing.
- Add SWC key mapping by handling `onKeyDown`/media button events in `MainActivity` and forwarding to Flutter channel.
- Add reverse camera handoff intent/package mapping per head unit firmware.
