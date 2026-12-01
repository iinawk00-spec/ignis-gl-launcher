import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/state/app_state.dart';
import 'settings_scaffold.dart';

class SystemMonitorSettingsPage extends StatelessWidget {
  const SystemMonitorSettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    return SettingsScaffold(title: 'System Monitor Settings', children: [
      SwitchListTile(title: Text('CPU utilization', style: t.text()), value: app.showCpu, onChanged: app.setShowCpu),
      SwitchListTile(title: Text('RAM usage', style: t.text()), value: app.showRam, onChanged: app.setShowRam),
      SwitchListTile(title: Text('Storage usage', style: t.text()), value: app.showStorage, onChanged: app.setShowStorage),
      SwitchListTile(title: Text('Outside temperature (physical sensor)', style: t.text()), subtitle: Text('Shows N/A if no supported sensor is available', style: t.text(size: 12, color: t.secondaryText)), value: app.showOutsideTemp, onChanged: app.setShowOutsideTemp),
      SwitchListTile(title: Text('Head Unit temperature', style: t.text()), value: app.showHeadUnitTemp, onChanged: app.setShowHeadUnitTemp),
      SwitchListTile(title: Text('CPU temperature (separate from battery temp)', style: t.text()), value: app.showCpuTemp, onChanged: app.setShowCpuTemp),
      const Divider(),
      Text('Temperature unit', style: t.text(weight: FontWeight.w600)),
      DropdownButton<String>(value: app.tempUnit, isExpanded: true, dropdownColor: t.isDark ? const Color(0xFF222730) : Colors.white,
        items: const [DropdownMenuItem(value: 'C', child: Text('Celsius (°C)')), DropdownMenuItem(value: 'F', child: Text('Fahrenheit (°F)'))],
        onChanged: (v){ if(v!=null) app.setTempUnit(v); }),
      Text('Refresh interval', style: t.text(weight: FontWeight.w600)),
      DropdownButton<int>(value: app.telemetryIntervalMs, isExpanded: true, dropdownColor: t.isDark ? const Color(0xFF222730) : Colors.white,
        items: [for (final ms in AppConstants.telemetryIntervalsMs) DropdownMenuItem(value: ms, child: Text('$ms ms${ms==3000 ? ' (default)' : ''}'))],
        onChanged: (v){ if(v!=null) app.setTelemetryIntervalMs(v); }),
      if (app.lowSpecMode) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Low-spec mode is on: blur disabled and polling should be conservative.', style: t.text(size: 12, color: Colors.orangeAccent))),
    ]);
  }
}
