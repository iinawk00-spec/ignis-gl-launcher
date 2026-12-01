import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../models/app_entry.dart';
import '../models/dock_slot.dart';
import '../services/native/native_app_manager.dart';
import '../pages/app_drawer_page.dart';

class DockWidget extends StatelessWidget {
  final AppThemeTokens tokens;
  const DockWidget({super.key, required this.tokens});

  IconData _iconFor(String key) {
    switch (key) {
      case 'video': return Icons.play_circle_outline;
      case 'music': return Icons.music_note;
      case 'zlink': return Icons.phone_android;
      case 'maps': return Icons.map_outlined;
      case 'apps': return Icons.apps;
      default: return Icons.android;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final slots = app.dockSlots;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          for (int i = 0; i < slots.length; i++) ...[
            Expanded(child: _DockSlotTile(slot: slots[i], tokens: tokens, fallbackIcon: _iconFor(slots[i].defaultIconKey))),
            if (i != slots.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _DockSlotTile extends StatelessWidget {
  final DockSlot slot;
  final AppThemeTokens tokens;
  final IconData fallbackIcon;
  const _DockSlotTile({required this.slot, required this.tokens, required this.fallbackIcon});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final bool isApps = slot.locked || slot.isApps;
    AppEntry? entry;
    bool notInstalled = false;
    if (isApps) {
      entry = null;
    } else if (slot.packageName != null && slot.packageName!.isNotEmpty) {
      entry = app.findApp(slot.packageName);
      notInstalled = app.appsLoaded && entry == null;
    }
    final label = isApps ? 'Apps' : (entry?.label ?? slot.defaultLabel);
    final Widget iconWidget;
    if (isApps) {
      iconWidget = Icon(Icons.apps, color: tokens.icon, size: 30);
    } else if (entry?.iconBytes != null) {
      iconWidget = Image.memory(entry!.iconBytes!, width: 34, height: 34, fit: BoxFit.contain);
    } else {
      iconWidget = Icon(fallbackIcon, color: notInstalled ? tokens.secondaryText : tokens.icon, size: 30);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        if (isApps) {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppDrawerPage()));
          return;
        }
        final pkg = slot.packageName;
        if (pkg == null || pkg.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No app assigned. Configure in Dock Settings.')));
          return;
        }
        final ok = await NativeAppManager.launchApp(pkg);
        if (!ok && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Not Installed: ${slot.defaultLabel}. Pick a replacement in Dock Settings.')));
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: Center(child: iconWidget)),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              notInstalled ? '$label (N/A)' : label,
              style: tokens.text(size: 11, color: notInstalled ? Colors.orangeAccent : tokens.secondaryText, weight: FontWeight.w500),
              maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
