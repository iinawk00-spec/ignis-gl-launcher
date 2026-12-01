import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../widgets/settings_tile_widget.dart';
import 'settings_scaffold.dart';
import 'music_settings_page.dart';
import 'dock_settings_page.dart';
import 'speedometer_settings_page.dart';
import 'system_monitor_settings_page.dart';
import 'vehicle_settings_page.dart';
import 'about_page.dart';

class SettingsPage extends StatefulWidget {
  final String? initialSection;
  const SettingsPage({super.key, this.initialSection});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _handledInitial = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_handledInitial && widget.initialSection == 'speedometer') {
      _handledInitial = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SpeedometerSettingsPage()));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final tokens = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    return SettingsScaffold(title: 'Settings', children: [
      SettingsTileWidget(tokens: tokens, icon: Icons.palette, title: 'Appearance', subtitle: 'Theme, glass, accent, font, night dim, low-spec', onTap: ()=>_appearance(context, app, tokens)),
      SettingsTileWidget(tokens: tokens, icon: Icons.home, title: 'Home Screen', subtitle: 'Widget visibility and layout options', onTap: ()=>_home(context, app, tokens)),
      SettingsTileWidget(tokens: tokens, icon: Icons.music_note, title: 'Music', subtitle: 'Default player, auto-detect, artwork, controls', onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (_) => const MusicSettingsPage()))),
      SettingsTileWidget(tokens: tokens, icon: Icons.speed, title: 'Speedometer', subtitle: 'GPS/OBD source, unit, mode, scale', onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (_) => const SpeedometerSettingsPage()))),
      SettingsTileWidget(tokens: tokens, icon: Icons.monitor_heart, title: 'System Monitor', subtitle: 'Metrics, temperatures, refresh interval', onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (_) => const SystemMonitorSettingsPage()))),
      SettingsTileWidget(tokens: tokens, icon: Icons.dock, title: 'Dock', subtitle: 'Customize slots 1-4, reorder, reset', onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (_) => const DockSettingsPage()))),
      SettingsTileWidget(tokens: tokens, icon: Icons.directions_car, title: 'Vehicle & General', subtitle: 'Vehicle profile, OBD hooks, startup, backup', onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (_) => const VehicleSettingsPage()))),
      SettingsTileWidget(tokens: tokens, icon: Icons.info_outline, title: 'About', subtitle: 'Author, version, compatibility', onTap: ()=>Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutPage()))),
      const SizedBox(height: 8),
      SettingsTileWidget(tokens: tokens, icon: Icons.backup, title: 'Backup / Restore', subtitle: 'Export, import, or reset local settings', onTap: ()=>_backup(context, app, tokens)),
    ]);
  }

  void _appearance(BuildContext context, AppState app, AppThemeTokens tokens) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => DraggableScrollableSheet(expand:false, initialChildSize:0.75, builder: (_, ctrl)=>Container(
      margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: tokens.isDark ? const Color(0xFF1C2026) : const Color(0xFFF2F4F7), borderRadius: BorderRadius.circular(18), border: Border.all(color: tokens.glassBorder)),
      child: StatefulBuilder(builder: (context, setS)=>ListView(controller: ctrl, children: [
        Text('Appearance', style: tokens.text(size: 20, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        _dropdown<AppThemeMode>(tokens, 'Theme mode', app.themeMode, const [AppThemeMode.light, AppThemeMode.dark, AppThemeMode.automatic], (v)=>app.setThemeMode(v!), (v)=>v.name),
        SwitchListTile(title: Text('Low-spec / Lightweight mode', style: tokens.text()), subtitle: Text('Disables blur/non-essential animations, increases default polling', style: tokens.text(size: 12, color: tokens.secondaryText)), value: app.lowSpecMode, onChanged: (v)=>app.setLowSpecMode(v)),
        _slider(tokens, 'Glass opacity', app.glassOpacity, 0.08, 0.35, (v)=>app.setGlassOpacity(v)),
        _slider(tokens, 'Blur intensity', app.blurIntensity, 0, 20, (v)=>app.setBlurIntensity(v)),
        _slider(tokens, 'Font scale', app.fontScale, 0.85, 1.35, (v)=>app.setFontScale(v)),
        _slider(tokens, 'Night dim overlay', app.nightDimOpacity, 0.0, 0.7, (v)=>app.setNightDimOpacity(v)),
        const SizedBox(height: 8),
        Text('Accent color', style: tokens.text(weight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final c in [const Color(0xFF7EC8E3), const Color(0xFF4FC3F7), const Color(0xFF80CBC4), const Color(0xFFFFB74D), const Color(0xFFB0BEC5)])
            GestureDetector(onTap: ()=>app.setAccentColor(c), child: CircleAvatar(backgroundColor: c, radius: 18, child: app.accentColor.value==c.value ? const Icon(Icons.check, color: Colors.black) : null)),
        ]),
      ])),
    )));
  }

  void _home(BuildContext context, AppState app, AppThemeTokens tokens) {
    showModalBottomSheet(context: context, backgroundColor: Colors.transparent, builder: (_) => Container(
      margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: tokens.isDark ? const Color(0xFF1C2026) : const Color(0xFFF2F4F7), borderRadius: BorderRadius.circular(18), border: Border.all(color: tokens.glassBorder)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Home Screen', style: tokens.text(size: 20, weight: FontWeight.w700)),
        SwitchListTile(title: Text('Speedometer', style: tokens.text()), value: app.showSpeedometer, onChanged: app.setShowSpeedometer),
        SwitchListTile(title: Text('Music window', style: tokens.text()), value: app.showMusic, onChanged: app.setShowMusic),
        SwitchListTile(title: Text('System monitor', style: tokens.text()), value: app.showSystemMonitor, onChanged: app.setShowSystemMonitor),
        SwitchListTile(title: Text('Dock', style: tokens.text()), value: app.showDock, onChanged: app.setShowDock),
        SwitchListTile(title: Text('Vehicle area', style: tokens.text()), value: app.showVehicle, onChanged: app.setShowVehicle),
        SwitchListTile(title: Text('Notification overlay', style: tokens.text()), value: app.showNotificationOverlay, onChanged: app.setShowNotificationOverlay),
      ]),
    ));
  }

  void _backup(BuildContext context, AppState app, AppThemeTokens tokens) {
    final controller = TextEditingController(text: const JsonEncoder.withIndent('  ').convert(app.exportConfig()));
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: tokens.isDark ? const Color(0xFF1C2026) : Colors.white,
      title: Text('Backup / Restore', style: tokens.text(weight: FontWeight.w700)),
      content: SizedBox(width: 560, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Export copies JSON below. To restore, paste JSON and press Import.', style: tokens.text(size: 12, color: tokens.secondaryText)),
        const SizedBox(height: 8),
        TextField(controller: controller, maxLines: 10, style: tokens.text(size: 11), decoration: const InputDecoration(border: OutlineInputBorder())),
      ])),
      actions: [
        TextButton(onPressed: () async { await Clipboard.setData(ClipboardData(text: controller.text)); if (context.mounted) Navigator.pop(context); }, child: const Text('Copy')),
        TextButton(onPressed: () async {
          try { final map = jsonDecode(controller.text) as Map<String, dynamic>; await app.importConfig(map); if (context.mounted) Navigator.pop(context); }
          catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid backup JSON'))); }
        }, child: const Text('Import')),
        TextButton(onPressed: () async { await app.resetAll(); if (context.mounted) Navigator.pop(context); }, child: const Text('Reset')),
        TextButton(onPressed: ()=>Navigator.pop(context), child: const Text('Close')),
      ],
    ));
  }

  static Widget _dropdown<T>(AppThemeTokens tokens, String label, T value, List<T> items, ValueChanged<T?> onChanged, String Function(T) name) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
      Expanded(child: Text(label, style: tokens.text())),
      DropdownButton<T>(value: value, dropdownColor: tokens.isDark ? const Color(0xFF222730) : Colors.white, items: [for (final i in items) DropdownMenuItem(value: i, child: Text(name(i)))], onChanged: onChanged),
    ]));
  }

  static Widget _slider(AppThemeTokens tokens, String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(label, style: tokens.text())), Text(value.toStringAsFixed(2), style: tokens.text(size: 12, color: tokens.secondaryText))]),
      Slider(value: value.clamp(min, max), min: min, max: max, onChanged: onChanged),
    ]);
  }
}
