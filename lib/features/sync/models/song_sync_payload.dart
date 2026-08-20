class SongSyncPayload {
  final int? songId;
  final String title;
  final String? artist;
  final String? musicalKey;
  final int bpm;
  final String timeSignature;
  final List<Map<String, dynamic>> sections;

  SongSyncPayload({
    this.songId,
    required this.title,
    this.artist,
    this.musicalKey,
    required this.bpm,
    this.timeSignature = '4/4',
    this.sections = const [],
  });

  Map<String, dynamic> toJson() => {
        'type': 'share_song',
        'songId': songId,
        'title': title,
        'artist': artist,
        'musicalKey': musicalKey,
        'bpm': bpm,
        'timeSignature': timeSignature,
        'sections': sections,
      };

  factory SongSyncPayload.fromJson(Map<String, dynamic> json) => SongSyncPayload(
        songId: json['songId'] as int?,
        title: json['title'] as String? ?? 'Untitled',
        artist: json['artist'] as String?,
        musicalKey: json['musicalKey'] as String?,
        bpm: (json['bpm'] as num?)?.toInt() ?? 120,
        timeSignature: json['timeSignature'] as String? ?? '4/4',
        sections: (json['sections'] as List?)
                ?.map((e) => Map<String, dynamic>.from(e as Map))
                .toList() ??
            const [],
      );
}
