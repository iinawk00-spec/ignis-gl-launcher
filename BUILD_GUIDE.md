# BUILD GUIDE

## Prerequisites

- Flutter SDK (stable) with Dart SDK >= 3.0.0
- Android SDK / Platform Tools
- Android SDK Platform 35 (or adjust `compileSdk/targetSdk`)
- JDK 17
- A 9"/10" Android head unit or Android emulator/tablet in landscape for UI checks

## Setup

```bash
cd ignis_gl_launcher
flutter --version
flutter pub get
```

If Android local config is missing, let Flutter create it or set `flutter.sdk` in `android/local.properties`.

## Analyze

```bash
flutter analyze
```

## Run (Debug)

```bash
flutter run
```

For a specific device:

```bash
flutter devices
flutter run -d <device_id>
```

## Build Release APK

```bash
flutter build apk --release
```

Output APK:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Build Debug APK

```bash
flutter build apk --debug
```

## Android Launcher Notes

- The manifest declares `HOME`, `DEFAULT`, and `LAUNCHER` categories.
- To use as launcher on a head unit, install APK then select it as Home/Launcher when pressing Home or via Android default app settings.
- Some head units lock the default launcher; OEM/firmware settings may be required.

## Before Release

1. Replace placeholder wallpaper/reference assets with the real supplied files.
2. Configure proper Android release signing (replace debug signing config).
3. Validate Notification Listener, GPS, thermal sensors, OBD2, SWC, and reverse camera on real target head units.
4. Test Low-Spec Mode on low/mid-spec devices.
