import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../services/native/native_media_bridge.dart';

class MusicControlWidget extends StatelessWidget {
  final AppThemeTokens tokens;
  const MusicControlWidget({super.key, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final media = app.mediaState;
    final hasTrack = media.hasTrack;
    final status = !media.permissionGranted
        ? 'Notification access needed for media controls'
        : (!media.hasSession ? 'No active media session' : (media.statusMessage ?? ''));
    Widget art;
    if (app.showAlbumArt && media.albumArtBase64 != null && media.albumArtBase64!.isNotEmpty) {
      try {
        art = Image.memory(base64Decode(media.albumArtBase64!), fit: BoxFit.cover);
      } catch (_) {
        art = _fallbackArt();
      }
    } else {
      art = _fallbackArt();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Row(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(borderRadius: BorderRadius.circular(12), child: art),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(hasTrack ? (media.title ?? 'Unknown title') : 'No track',
                          style: tokens.text(size: 20, weight: FontWeight.w700),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(hasTrack ? (media.artist ?? 'Unknown artist') : (status.isNotEmpty ? status : 'Open a media app'),
                          style: tokens.text(size: 13, color: tokens.secondaryText),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (!media.permissionGranted)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: NativeMediaBridge.openNotificationListenerSettings,
                              icon: Icon(Icons.security, size: 16, color: tokens.accent),
                              label: Text('Grant access', style: tokens.text(size: 12, color: tokens.accent, weight: FontWeight.w600)),
                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _ProgressBar(tokens: tokens, positionMs: media.positionMs, durationMs: media.durationMs, enabled: hasTrack),
          if (app.showPlaybackControls) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Ctrl(icon: Icons.shuffle, tokens: tokens, onTap: hasTrack ? NativeMediaBridge.shuffle : null),
                _Ctrl(icon: Icons.skip_previous, tokens: tokens, onTap: hasTrack ? NativeMediaBridge.previous : null),
                _Ctrl(icon: media.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, tokens: tokens, size: 44, accent: true, onTap: hasTrack ? NativeMediaBridge.playPause : null),
                _Ctrl(icon: Icons.skip_next, tokens: tokens, onTap: hasTrack ? NativeMediaBridge.next : null),
                _Ctrl(icon: Icons.repeat, tokens: tokens, onTap: hasTrack ? NativeMediaBridge.repeat : null),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _fallbackArt() {
    return Container(
      color: tokens.glassFill,
      child: Icon(Icons.music_note, color: tokens.secondaryText, size: 42),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final AppThemeTokens tokens;
  final int positionMs;
  final int durationMs;
  final bool enabled;
  const _ProgressBar({required this.tokens, required this.positionMs, required this.durationMs, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final dur = durationMs > 0 ? durationMs : 1;
    final pos = positionMs.clamp(0, dur);
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            activeTrackColor: tokens.accent,
            inactiveTrackColor: tokens.glassBorder.withOpacity(0.4),
            thumbColor: tokens.accent,
          ),
          child: Slider(
            value: pos.toDouble(),
            min: 0,
            max: dur.toDouble(),
            onChanged: enabled ? (v) => NativeMediaBridge.seekTo(v.toInt()) : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(Formatters.durationMs(pos), style: tokens.text(size: 11, color: tokens.secondaryText)),
              Text(Formatters.durationMs(durationMs), style: tokens.text(size: 11, color: tokens.secondaryText)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Ctrl extends StatelessWidget {
  final IconData icon;
  final AppThemeTokens tokens;
  final VoidCallback? onTap;
  final double size;
  final bool accent;
  const _Ctrl({required this.icon, required this.tokens, this.onTap, this.size = 28, this.accent = false});

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? tokens.secondaryText.withOpacity(0.35) : (accent ? tokens.accent : tokens.icon);
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: size, color: color),
      splashRadius: 22,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    );
  }
}
