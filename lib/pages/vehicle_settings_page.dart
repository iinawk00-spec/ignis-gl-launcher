import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../services/native/native_vehicle_bridge.dart';
import '../services/native/native_app_manager.dart';
import 'settings_scaffold.dart';

class VehicleSettingsPage extends StatelessWidget {
  const VehicleSettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    final v = app.vehicleState;
    return SettingsScaffold(title: 'Vehicle & General', children: [
      Text('Vehicle profile', style: t.text(size: 16, weight: FontWeight.w700)),
      const SizedBox(height: 8),
      TextFormField(initialValue: app.vehicleName, decoration: const InputDecoration(labelText: 'Vehicle name', border: OutlineInputBorder()), onChanged: app.setVehicleName),
      const SizedBox(height: 12),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: Text('Auto-launch on boot/ACC (hook)', style: t.text()), subtitle: Text('Requires BOOT_COMPLETED receiver and head unit boot policy; may be firmware-dependent.', style: t.text(size: 12, color: t.secondaryText)), value: app.autoLaunchOnBoot, onChanged: app.setAutoLaunchOnBoot),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: Text('Screen saver option', style: t.text()), subtitle: Text('Placeholder setting; behavior depends on head unit firmware/power policy.', style: t.text(size: 12, color: t.secondaryText)), value: app.screenSaverEnabled, onChanged: app.setScreenSaverEnabled),
      const Divider(),
      Text('OBD2 / Vehicle hooks', style: t.text(size: 16, weight: FontWeight.w700)),
      ListTile(contentPadding: EdgeInsets.zero, title: Text('OBD2 status', style: t.text()), subtitle: Text(v.statusMessage ?? (v.obdConnected ? 'Connected${v.obdDeviceName != null ? ' to ${v.obdDeviceName}' : ''}' : 'Not connected'), style: t.text(size: 12, color: t.secondaryText)),
        trailing: Wrap(spacing: 8, children: [
          ElevatedButton(onPressed: () async { final ok = await NativeVehicleBridge.connectObd(null); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'OBD connect requested' : 'OBD connect failed/unavailable'))); }, child: const Text('Connect')),
          OutlinedButton(onPressed: NativeVehicleBridge.disconnectObd, child: const Text('Disconnect')),
        ])),
      ListTile(contentPadding: EdgeInsets.zero, title: Text('Battery voltage', style: t.text()), subtitle: Text(v.batteryVoltage == null ? 'N/A (requires OBD2/supported source)' : '${v.batteryVoltage!.toStringAsFixed(2)} V', style: t.text(size: 12, color: t.secondaryText))),
      ListTile(contentPadding: EdgeInsets.zero, title: Text('Engine coolant temp', style: t.text()), subtitle: Text(v.engineCoolantTempC == null ? 'N/A (requires OBD2/supported source)' : '${v.engineCoolantTempC!.toStringAsFixed(0)} °C', style: t.text(size: 12, color: t.secondaryText))),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: Text('Reverse camera handoff (hook)', style: t.text()), subtitle: Text('Firmware-dependent. Enable only if your head unit supports external handoff intent/package.', style: t.text(size: 12, color: t.secondaryText)), value: app.reverseCameraHandoffEnabled, onChanged: app.setReverseCameraHandoffEnabled),
      TextFormField(initialValue: app.reverseCameraPackage, decoration: const InputDecoration(labelText: 'Reverse camera package (optional)', border: OutlineInputBorder()), onChanged: app.setReverseCameraPackage),
      const SizedBox(height: 8),
      ElevatedButton(onPressed: app.reverseCameraHandoffEnabled ? NativeVehicleBridge.requestReverseCameraHandoff : null, child: const Text('Test reverse camera handoff')),
      const Divider(),
      Text('Typical head unit quick actions', style: t.text(size: 16, weight: FontWeight.w700)),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _quick(context, t, 'Android Settings', ()=>NativeAppManager.openAndroidSettings()),
        _quick(context, t, 'Bluetooth Settings', ()=>NativeAppManager.openAndroidSettings('android.settings.BLUETOOTH_SETTINGS')),
        _quick(context, t, 'Wi-Fi Settings', ()=>NativeAppManager.openAndroidSettings('android.settings.WIFI_SETTINGS')),
        _quick(context, t, 'Date/Time', ()=>NativeAppManager.openAndroidSettings('android.settings.DATE_SETTINGS')),
      ]),
      const SizedBox(height: 12),
      Text('Steering Wheel Control (SWC): key-event hook support is provided in native layer; actual mapping depends on head unit firmware. This app does not fake SWC functionality.', style: t.text(size: 12, color: t.secondaryText)),
    ]);
  }

  Widget _quick(BuildContext context, dynamic t, String label, VoidCallback onTap) {
    return OutlinedButton(onPressed: onTap, child: Text(label));
  }
}
