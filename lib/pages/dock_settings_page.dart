import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../models/app_entry.dart';
import 'app_drawer_page.dart';
import 'settings_scaffold.dart';

class DockSettingsPage extends StatelessWidget {
  const DockSettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    return SettingsScaffold(title: 'Dock Settings', children: [
      Text('Slots 1-4 are customizable. Slot 5 is locked to Apps.', style: t.text(size: 12, color: t.secondaryText)),
      const SizedBox(height: 12),
      for (int i = 0; i < app.dockSlots.length; i++) _slot(context, app, t, i),
      const SizedBox(height: 12),
      ElevatedButton.icon(onPressed: app.resetDock, icon: const Icon(Icons.restore), label: const Text('Restore default dock')),
    ]);
  }

  Widget _slot(BuildContext context, AppState app, AppThemeTokens t, int index) {
    final slot = app.dockSlots[index];
    final AppEntry? entry = app.findApp(slot.packageName);
    final locked = slot.locked;
    final label = locked ? 'Apps (locked)' : slot.defaultLabel;
    final value = locked ? 'Opens App Drawer' : (slot.packageName == null || slot.packageName!.isEmpty ? 'Not assigned' : (entry?.label ?? '${slot.packageName} (Not Installed)'));
    return Card(
      color: t.glassFill,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Slot ${index + 1}: $label', style: t.text(weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(value, style: t.text(size: 12, color: t.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          if (!locked) ...[
            IconButton(icon: Icon(Icons.arrow_upward, color: index>0?t.icon:t.secondaryText.withOpacity(0.3)), onPressed: index>0 ? ()=>app.reorderDockSlots(index, index-1) : null),
            IconButton(icon: Icon(Icons.arrow_downward, color: index<3?t.icon:t.secondaryText.withOpacity(0.3)), onPressed: index<3 ? ()=>app.reorderDockSlots(index, index+1) : null),
            IconButton(icon: Icon(Icons.apps, color: t.icon), tooltip: 'Pick app', onPressed: () async {
              final pkg = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const AppDrawerPage(pickMode: true)));
              if (pkg != null) await app.setDockSlotPackage(index, pkg);
            }),
            IconButton(icon: Icon(Icons.clear, color: t.icon), tooltip: 'Clear', onPressed: ()=>app.setDockSlotPackage(index, null)),
          ] else Icon(Icons.lock, color: t.secondaryText),
        ]),
      ),
    );
  }
}
