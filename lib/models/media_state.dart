class MediaState {
  final bool permissionGranted;
  final bool hasSession;
  final String? packageName;
  final String? title;
  final String? artist;
  final String? albumArtBase64;
  final int positionMs;
  final int durationMs;
  final bool isPlaying;
  final String? statusMessage;

  const MediaState({
    this.permissionGranted = false,
    this.hasSession = false,
    this.packageName,
    this.title,
    this.artist,
    this.albumArtBase64,
    this.positionMs = 0,
    this.durationMs = 0,
    this.isPlaying = false,
    this.statusMessage,
  });

  static const empty = MediaState(statusMessage: 'No active media');

  bool get hasTrack => hasSession && (title != null && title!.isNotEmpty);

  MediaState copyWith({
    bool? permissionGranted,
    bool? hasSession,
    String? packageName,
    String? title,
    String? artist,
    String? albumArtBase64,
    bool clearAlbumArt = false,
    int? positionMs,
    int? durationMs,
    bool? isPlaying,
    String? statusMessage,
    bool clearStatus = false,
  }) {
    return MediaState(
      permissionGranted: permissionGranted ?? this.permissionGranted,
      hasSession: hasSession ?? this.hasSession,
      packageName: packageName ?? this.packageName,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      albumArtBase64: clearAlbumArt ? null : (albumArtBase64 ?? this.albumArtBase64),
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      isPlaying: isPlaying ?? this.isPlaying,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
    );
  }

  factory MediaState.fromMap(Map<dynamic, dynamic> map) {
    return MediaState(
      permissionGranted: map['permissionGranted'] as bool? ?? false,
      hasSession: map['hasSession'] as bool? ?? false,
      packageName: map['packageName'] as String?,
      title: map['title'] as String?,
      artist: map['artist'] as String?,
      albumArtBase64: map['albumArtBase64'] as String?,
      positionMs: (map['positionMs'] as num?)?.toInt() ?? 0,
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
      isPlaying: map['isPlaying'] as bool? ?? false,
      statusMessage: map['statusMessage'] as String?,
    );
  }
}
