import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../models/app_entry.dart';
import '../services/native/native_app_manager.dart';
import '../widgets/glass_panel_widget.dart';

class AppDrawerPage extends StatefulWidget {
  final bool pickMode; // if true, returns selected packageName
  const AppDrawerPage({super.key, this.pickMode = false});
  @override
  State<AppDrawerPage> createState() => _AppDrawerPageState();
}

class _AppDrawerPageState extends State<AppDrawerPage> {
  String query = '';
  bool sortAz = true;
  String filter = 'all'; // all,favorites,hidden

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final tokens = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    List<AppEntry> apps = List.of(app.installedApps);
    if (filter == 'favorites') apps = apps.where((a) => app.favoritePackages.contains(a.packageName)).toList();
    if (filter == 'hidden') apps = apps.where((a) => app.hiddenPackages.contains(a.packageName)).toList();
    if (filter == 'all') apps = apps.where((a) => !app.hiddenPackages.contains(a.packageName)).toList();
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      apps = apps.where((a) => a.label.toLowerCase().contains(q) || a.packageName.toLowerCase().contains(q)).toList();
    }
    apps.sort((a,b)=> sortAz ? a.label.toLowerCase().compareTo(b.label.toLowerCase()) : b.label.toLowerCase().compareTo(a.label.toLowerCase()));

    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Image.asset(tokens.wallpaperAsset, fit: BoxFit.cover, errorBuilder: (_,__,___)=>Container(color: tokens.isDark?Colors.black:Colors.white)),
        Container(color: tokens.isDark ? Colors.black.withOpacity(0.25) : Colors.white.withOpacity(0.15)),
        SafeArea(child: Padding(
          padding: const EdgeInsets.all(16),
          child: GlassPanelWidget(tokens: tokens, borderRadius: BorderRadius.circular(20), padding: const EdgeInsets.all(16), child: Column(children: [
            Row(children: [
              IconButton(icon: Icon(Icons.arrow_back, color: tokens.icon), onPressed: ()=>Navigator.pop(context)),
              Expanded(child: Text(widget.pickMode ? 'Pick App' : 'Apps', style: tokens.text(size: 22, weight: FontWeight.w700))),
              IconButton(icon: Icon(sortAz ? Icons.sort_by_alpha : Icons.sort, color: tokens.icon), tooltip: 'Sort', onPressed: ()=>setState(()=>sortAz=!sortAz)),
              IconButton(icon: Icon(Icons.settings_applications, color: tokens.icon), tooltip: 'Android Settings', onPressed: ()=>NativeAppManager.openAndroidSettings()),
            ]),
            const SizedBox(height: 8),
            TextField(
              onChanged: (v)=>setState(()=>query=v),
              style: tokens.text(size: 14),
              decoration: InputDecoration(
                hintText: 'Search apps...',
                hintStyle: tokens.text(size: 14, color: tokens.secondaryText),
                prefixIcon: Icon(Icons.search, color: tokens.secondaryText),
                filled: true,
                fillColor: tokens.glassFill,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: tokens.glassBorder)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: tokens.glassBorder)),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              _filterChip(tokens, 'all', 'All'),
              _filterChip(tokens, 'favorites', 'Favorites'),
              _filterChip(tokens, 'hidden', 'Hidden'),
            ]),
            const SizedBox(height: 8),
            Expanded(child: apps.isEmpty
              ? Center(child: Text('No apps found', style: tokens.text(color: tokens.secondaryText)))
              : GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6, childAspectRatio: 0.85, crossAxisSpacing: 8, mainAxisSpacing: 8),
                  itemCount: apps.length,
                  itemBuilder: (context, i) {
                    final a = apps[i];
                    final fav = app.favoritePackages.contains(a.packageName);
                    final hidden = app.hiddenPackages.contains(a.packageName);
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        if (widget.pickMode) { Navigator.pop(context, a.packageName); return; }
                        await NativeAppManager.launchApp(a.packageName);
                      },
                      onLongPress: () => _showAppMenu(context, app, tokens, a, fav, hidden),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        SizedBox(width: 44, height: 44, child: a.iconBytes != null ? Image.memory(a.iconBytes!, fit: BoxFit.contain) : Icon(Icons.android, color: tokens.icon, size: 34)),
                        const SizedBox(height: 6),
                        Text(a.label, style: tokens.text(size: 11), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                        if (fav) Icon(Icons.star, size: 12, color: tokens.accent),
                      ]),
                    );
                  },
                )),
          ])),
        )),
      ]),
    );
  }

  Widget _filterChip(AppThemeTokens tokens, String value, String label) {
    final sel = filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: sel,
      onSelected: (_) => setState(()=>filter=value),
      selectedColor: tokens.accent.withOpacity(0.25),
      labelStyle: tokens.text(size: 12, color: sel ? tokens.primaryText : tokens.secondaryText),
      backgroundColor: tokens.glassFill,
      side: BorderSide(color: tokens.glassBorder),
    );
  }

  void _showAppMenu(BuildContext context, AppState app, AppThemeTokens tokens, AppEntry a, bool fav, bool hidden) {
    showModalBottomSheet(context: context, backgroundColor: Colors.transparent, builder: (_) => Padding(
      padding: const EdgeInsets.all(16),
      child: GlassPanelWidget(tokens: tokens, padding: const EdgeInsets.all(8), child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(title: Text(a.label, style: tokens.text(weight: FontWeight.w700)), subtitle: Text(a.packageName, style: tokens.text(size: 11, color: tokens.secondaryText))),
        ListTile(leading: Icon(fav ? Icons.star : Icons.star_border, color: tokens.icon), title: Text(fav ? 'Remove favorite' : 'Add favorite', style: tokens.text()), onTap: () { app.toggleFavorite(a.packageName); Navigator.pop(context); }),
        ListTile(leading: Icon(hidden ? Icons.visibility : Icons.visibility_off, color: tokens.icon), title: Text(hidden ? 'Unhide app' : 'Hide app', style: tokens.text()), onTap: () { app.toggleHidden(a.packageName); Navigator.pop(context); }),
        if (widget.pickMode) ListTile(leading: Icon(Icons.check, color: tokens.accent), title: Text('Select this app', style: tokens.text()), onTap: () { Navigator.pop(context); Navigator.pop(context, a.packageName); }),
      ])),
    ));
  }
}
