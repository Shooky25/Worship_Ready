class ProfileData {
  final String name;
  final String church;
  final String yearsPlaying;
  final String bio;
  final List<String> instruments;
  final List<String> roles;
  final List<String> genres;
  final String vocalRange;
  final String experienceLevel;

  const ProfileData({
    this.name = '',
    this.church = '',
    this.yearsPlaying = '',
    this.bio = '',
    this.instruments = const [],
    this.roles = const [],
    this.genres = const [],
    this.vocalRange = '',
    this.experienceLevel = '',
  });

  static const _instrumentIcons = ['guitar', 'bass', 'keys', 'drums', 'vocals', 'sound'];
  static const _roleOptions = [
    'Worship leader', 'Lead guitar', 'Rhythm guitar', 'Bass',
    'Keys', 'Drums', 'Vocals', 'Sound',
  ];
  static const _genreOptions = [
    'Contemporary', 'Gospel', 'Rock', 'Hymns', 'Jazz',
    'R&B', 'Folk', 'Latin', 'Classical', 'Hip Hop',
    'Soul', 'Blues', 'Country', 'Electronic', 'Acoustic',
  ];
  static const _vocalRangeOptions = [
    'Soprano', 'Mezzo-Soprano', 'Alto', 'Tenor', 'Baritone', 'Bass',
  ];
  static const _experienceOptions = [
    'Beginner', 'Intermediate', 'Advanced', 'Professional',
  ];

  static const allInstruments = _instrumentIcons;
  static const allRoles = _roleOptions;
  static const allGenres = _genreOptions;
  static const allVocalRanges = _vocalRangeOptions;
  static const allExperienceLevels = _experienceOptions;

  ProfileData copyWith({
    String? name,
    String? church,
    String? yearsPlaying,
    String? bio,
    List<String>? instruments,
    List<String>? roles,
    List<String>? genres,
    String? vocalRange,
    String? experienceLevel,
  }) => ProfileData(
    name: name ?? this.name,
    church: church ?? this.church,
    yearsPlaying: yearsPlaying ?? this.yearsPlaying,
    bio: bio ?? this.bio,
    instruments: instruments ?? this.instruments,
    roles: roles ?? this.roles,
    genres: genres ?? this.genres,
    vocalRange: vocalRange ?? this.vocalRange,
    experienceLevel: experienceLevel ?? this.experienceLevel,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'church': church,
    'yearsPlaying': yearsPlaying,
    'bio': bio,
    'instruments': instruments,
    'roles': roles,
    'genres': genres,
    'vocalRange': vocalRange,
    'experienceLevel': experienceLevel,
  };

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
    name: json['name'] as String? ?? '',
    church: json['church'] as String? ?? '',
    yearsPlaying: json['yearsPlaying'] as String? ?? '',
    bio: json['bio'] as String? ?? '',
    instruments: (json['instruments'] as List<dynamic>?)
        ?.map((e) => e as String).toList() ?? [],
    roles: (json['roles'] as List<dynamic>?)
        ?.map((e) => e as String).toList() ?? [],
    genres: (json['genres'] as List<dynamic>?)
        ?.map((e) => e as String).toList() ?? [],
    vocalRange: json['vocalRange'] as String? ?? '',
    experienceLevel: json['experienceLevel'] as String? ?? '',
  );
}
