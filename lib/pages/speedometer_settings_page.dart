import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../services/native/native_speed_bridge.dart';
import 'settings_scaffold.dart';

class SpeedometerSettingsPage extends StatelessWidget {
  const SpeedometerSettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    return SettingsScaffold(title: 'Speedometer Settings', children: [
      Text('Speed source', style: t.text(weight: FontWeight.w600)),
      DropdownButton<String>(value: app.speedSource, isExpanded: true, dropdownColor: t.isDark ? const Color(0xFF222730) : Colors.white,
        items: const [DropdownMenuItem(value: 'gps', child: Text('GPS (NativeSpeedBridge)')), DropdownMenuItem(value: 'obd', child: Text('OBD2 (NativeVehicleBridge hook)'))],
        onChanged: (v){ if(v!=null) app.setSpeedSource(v); }),
      Text('Unit', style: t.text(weight: FontWeight.w600)),
      DropdownButton<String>(value: app.speedUnit, isExpanded: true, dropdownColor: t.isDark ? const Color(0xFF222730) : Colors.white,
        items: const [DropdownMenuItem(value: 'kmh', child: Text('km/h')), DropdownMenuItem(value: 'mph', child: Text('mph'))],
        onChanged: (v){ if(v!=null) app.setSpeedUnit(v); }),
      SwitchListTile(title: Text('Analog mode', style: t.text()), subtitle: Text('Shows circular progress arc; digital speed remains primary', style: t.text(size: 12, color: t.secondaryText)), value: app.speedAnalog, onChanged: app.setSpeedAnalog),
      Text('Max speed scale', style: t.text(weight: FontWeight.w600)),
      DropdownButton<int>(value: app.speedMaxScale, isExpanded: true, dropdownColor: t.isDark ? const Color(0xFF222730) : Colors.white,
        items: const [DropdownMenuItem(value: 120, child: Text('120')), DropdownMenuItem(value: 180, child: Text('180')), DropdownMenuItem(value: 240, child: Text('240'))],
        onChanged: (v){ if(v!=null) app.setSpeedMaxScale(v); }),
      const Divider(),
      ListTile(contentPadding: EdgeInsets.zero, title: Text('GPS permission', style: t.text(weight: FontWeight.w600)), subtitle: Text(app.gpsPermissionGranted ? 'Granted' : 'Not granted', style: t.text(size: 12, color: app.gpsPermissionGranted ? t.secondaryText : Colors.orangeAccent)),
        trailing: ElevatedButton(onPressed: () async { final ok = await NativeSpeedBridge.requestLocationPermission(); app.updateGps(permissionGranted: ok, statusMessage: ok ? 'Waiting for GPS fix' : 'GPS permission needed'); }, child: const Text('Request'))),
      Text('GPS status: ${app.gpsStatusMessage ?? (app.gpsHasFix ? 'Fix acquired' : 'Unknown')}', style: t.text(size: 12, color: t.secondaryText)),
      Text('OBD status: ${app.vehicleState.statusMessage ?? (app.vehicleState.obdConnected ? 'Connected' : 'Not connected')}', style: t.text(size: 12, color: t.secondaryText)),
    ]);
  }
}
