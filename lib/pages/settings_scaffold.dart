import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../widgets/glass_panel_widget.dart';

class SettingsScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const SettingsScaffold({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final tokens = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Image.asset(tokens.wallpaperAsset, fit: BoxFit.cover, errorBuilder: (_,__,___)=>Container(color: tokens.isDark?Colors.black:Colors.white)),
        Container(color: tokens.isDark ? Colors.black.withOpacity(0.2) : Colors.white.withOpacity(0.12)),
        SafeArea(child: Padding(
          padding: const EdgeInsets.all(16),
          child: GlassPanelWidget(tokens: tokens, borderRadius: BorderRadius.circular(20), padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              IconButton(icon: Icon(Icons.arrow_back, color: tokens.icon), onPressed: ()=>Navigator.pop(context)),
              Expanded(child: Text(title, style: tokens.text(size: 22, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 8),
            Expanded(child: ListView(children: children)),
          ])),
        )),
      ]),
    );
  }
}
