import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../services/native/native_media_bridge.dart';
import 'settings_scaffold.dart';

class MusicSettingsPage extends StatelessWidget {
  const MusicSettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final t = app.resolveTokens(MediaQuery.platformBrightnessOf(context));
    final players = <String,String>{
      'auto':'Auto Detect',
      'spotify':'Spotify',
      'youtube_music':'YouTube Music',
      'musicolet':'Musicolet',
      'poweramp':'Poweramp',
    };
    return SettingsScaffold(title: 'Music Settings', children: [
      Text('Default music player', style: t.text(weight: FontWeight.w600)),
      const SizedBox(height: 6),
      DropdownButton<String>(value: players.containsKey(app.defaultMusicPlayer) ? app.defaultMusicPlayer : 'auto', isExpanded: true, dropdownColor: t.isDark ? const Color(0xFF222730) : Colors.white,
        items: [for (final e in players.entries) DropdownMenuItem(value: e.key, child: Text(e.value))], onChanged: (v){ if(v!=null) app.setDefaultMusicPlayer(v); }),
      SwitchListTile(title: Text('Automatic media detection', style: t.text()), value: app.autoDetectMedia, onChanged: app.setAutoDetectMedia),
      SwitchListTile(title: Text('Show album artwork', style: t.text()), value: app.showAlbumArt, onChanged: app.setShowAlbumArt),
      SwitchListTile(title: Text('Show playback controls', style: t.text()), value: app.showPlaybackControls, onChanged: app.setShowPlaybackControls),
      const Divider(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Notification listener permission', style: t.text(weight: FontWeight.w600)),
        subtitle: Text(app.mediaState.permissionGranted ? 'Granted' : 'Not granted - required for active media session/controls', style: t.text(size: 12, color: app.mediaState.permissionGranted ? t.secondaryText : Colors.orangeAccent)),
        trailing: ElevatedButton(onPressed: NativeMediaBridge.openNotificationListenerSettings, child: const Text('Open')),
      ),
      Text('Status: ${app.mediaState.statusMessage ?? (app.mediaState.hasSession ? 'Active session detected' : 'No active media session')}', style: t.text(size: 12, color: t.secondaryText)),
    ]);
  }
}
