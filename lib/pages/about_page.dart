import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/state/app_state.dart';
import 'settings_scaffold.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    return SettingsScaffold(title: 'About', children: [
      ListTile(contentPadding: EdgeInsets.zero, title: Text(AppConstants.appName, style: t.text(size: 20, weight: FontWeight.w700)), subtitle: Text('Lightweight Android automotive launcher for Suzuki Ignis GL', style: t.text(size: 13, color: t.secondaryText))),
      const Divider(),
      _row(t, 'Author', '${AppConstants.author} (${AppConstants.authorHandle})'),
      _row(t, 'Version', '${AppConstants.appVersion}+${AppConstants.buildNumber}'),
      _row(t, 'Target platform', 'Flutter/Dart + Android Native (Kotlin)'),
      _row(t, 'Minimum Android', 'Android 7.0 (API 24, Nougat)'),
      _row(t, 'Target screens', 'Landscape 9"/10" head units, 16:9 responsive'),
      _row(t, 'Theme mode', app.themeMode.name),
      _row(t, 'Low-spec mode', app.lowSpecMode ? 'Enabled' : 'Disabled'),
      const SizedBox(height: 12),
      Text('Compatibility note: Native features depend on head unit hardware/firmware and granted permissions. Unavailable sensors/features show N/A or clear status messages.', style: t.text(size: 12, color: t.secondaryText)),
    ]);
  }

  Widget _row(dynamic t, String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [Expanded(child: Text(k, style: t.text(color: t.secondaryText))), Text(v, style: t.text(weight: FontWeight.w600))]),
  );
}
