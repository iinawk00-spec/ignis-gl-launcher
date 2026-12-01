# DEVICE COMPATIBILITY

## Target

- **Minimum:** Android 7.0 (API 24 / Nougat)
- **Screen:** Landscape 9"/10" head units, 16:9 target, responsive across resolutions and DPIs
- **Vehicle aesthetic:** Suzuki Ignis GL Silky Silver / European liquid glass

## Android 7+ Compatibility

- `minSdk = 24` in `android/app/build.gradle`.
- Runtime permission checks used for location and Bluetooth (API 31+).
- MediaSession/NotificationListener APIs used with safe guards.
- Thermal/sysfs reads are best-effort and return `N/A` when unavailable.
- No dependency on Android 8+ only APIs without checks.

## Low/Mid-Spec Optimizations

- Low-Spec Mode toggle:
  - disables blur (`BackdropFilter` bypassed)
  - reduces glass/transparency overhead
  - enforces conservative telemetry polling
- Lean widget tree and proportional layout.
- App icons cached in memory after load.
- No fake continuous network polling.

## Requires Real Head Unit / Firmware Testing

| Feature | Status | Notes |
|---|---|---|
| MediaSession metadata/controls | Partial/device-dependent | Requires Notification Listener permission and active media session support. |
| Thermal sensors | Device-dependent | Many head units expose limited/no thermal nodes; app shows `N/A`. |
| External/BT ambient temp | Device-dependent | Only physical ambient sensor readings shown; otherwise `N/A`. |
| OBD2 Bluetooth | Hook/firmware-dependent | Baseline provides honest hook/status; real ELM327 protocol integration and vehicle tests required. |
| SWC key events | Hook/firmware-dependent | Needs head unit key mapping validation. |
| Reverse camera handoff | Hook/firmware-dependent | Intent/package behavior varies by OEM firmware. |
| Boot/ACC auto-launch | Firmware-dependent | Some head units block boot receivers or override HOME app. |

## Known Limitations

- Placeholder wallpaper/reference images must be replaced with real supplied assets.
- OBD2 telemetry is not faked; baseline reports unavailable unless proper adapter integration is implemented and tested.
- Full notification center mirroring is not implemented; compact status overlay is provided.
