# ANDROID PERMISSIONS

## Declared Permissions

| Permission | Purpose | Notes |
|---|---|---|
| `QUERY_ALL_PACKAGES` | Discover installed launchable apps for app drawer/dock | Required for broad launcher behavior; validate policy for target distribution. |
| `ACCESS_FINE_LOCATION` | GPS speedometer | Runtime permission on Android 6+; app shows clear status when denied. |
| `ACCESS_COARSE_LOCATION` | GPS fallback | Runtime permission. |
| `RECEIVE_BOOT_COMPLETED` | Auto-launch on boot hook | Firmware/head unit policy may block auto-launch. |
| `BLUETOOTH` / `BLUETOOTH_ADMIN` (maxSdk 30) | Legacy OBD2 Bluetooth hook | Android 12+ uses new Bluetooth permissions. |
| `BLUETOOTH_CONNECT` | OBD2 Bluetooth hook on Android 12+ | Runtime permission on API 31+. |
| `BLUETOOTH_SCAN` | OBD2 device discovery hook on Android 12+ | `neverForLocation` flag set. |
| `ACCESS_NETWORK_STATE` | Optional status/future-safe extension | Not used for fake/cloud data. |

## Special Access

| Access | Component | Purpose |
|---|---|---|
| Notification Listener | `IgnisNotificationListenerService` | MediaSessionManager access for active media metadata/controls. User must grant manually in Android settings. |

## Manifest Components

- `MainActivity`: launcher/home activity with `HOME`, `DEFAULT`, `LAUNCHER` categories.
- `IgnisNotificationListenerService`: bound notification listener service.
- `BootReceiver`: receives `BOOT_COMPLETED` / quickboot action; only acts if user enabled auto-launch.

## Runtime Behavior

- Missing permissions never crash the app; UI shows clear status.
- GPS permission requested when needed.
- Notification access opens Android settings; no fake media data shown before grant.
