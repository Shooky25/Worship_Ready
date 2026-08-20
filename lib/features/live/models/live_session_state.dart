class LiveSessionState {
  final String sessionId;
  final int? serviceId;
  final int? currentSongId;
  final int currentSongIndex;
  final String? currentSectionId;
  final int revision;
  final String hostDeviceId;
  final LiveSessionStatus status;
  final DateTime lastUpdated;
  final bool isLocked;
  final String? repeatSectionId;

  LiveSessionState({
    required this.sessionId,
    this.serviceId,
    this.currentSongId,
    this.currentSongIndex = 0,
    this.currentSectionId,
    this.revision = 0,
    required this.hostDeviceId,
    this.status = LiveSessionStatus.idle,
    DateTime? lastUpdated,
    this.isLocked = false,
    this.repeatSectionId,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  LiveSessionState copyWith({
    int? serviceId,
    int? currentSongId,
    int? currentSongIndex,
    String? currentSectionId,
    bool clearSectionId = false,
    int? revision,
    LiveSessionStatus? status,
    bool? isLocked,
    String? repeatSectionId,
  }) => LiveSessionState(
    sessionId: sessionId,
    serviceId: serviceId ?? this.serviceId,
    currentSongId: currentSongId ?? this.currentSongId,
    currentSongIndex: currentSongIndex ?? this.currentSongIndex,
    currentSectionId: clearSectionId ? null : (currentSectionId ?? this.currentSectionId),
    revision: revision ?? this.revision + 1,
    hostDeviceId: hostDeviceId,
    status: status ?? this.status,
    lastUpdated: DateTime.now(),
    isLocked: isLocked ?? this.isLocked,
    repeatSectionId: repeatSectionId ?? this.repeatSectionId,
  );

  Map<String, dynamic> toJson() => {
    'sessionId': sessionId,
    'serviceId': serviceId,
    'currentSongId': currentSongId,
    'currentSongIndex': currentSongIndex,
    'currentSectionId': currentSectionId,
    'revision': revision,
    'hostDeviceId': hostDeviceId,
    'status': status.name,
    'lastUpdated': lastUpdated.toIso8601String(),
    'isLocked': isLocked,
    'repeatSectionId': repeatSectionId,
  };

  factory LiveSessionState.fromJson(Map<String, dynamic> json) => LiveSessionState(
    sessionId: json['sessionId'] as String,
    serviceId: json['serviceId'] as int?,
    currentSongId: json['currentSongId'] as int?,
    currentSongIndex: json['currentSongIndex'] as int? ?? 0,
    currentSectionId: json['currentSectionId'] as String?,
    revision: json['revision'] as int? ?? 0,
    hostDeviceId: json['hostDeviceId'] as String,
    status: LiveSessionStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => LiveSessionStatus.idle,
    ),
    lastUpdated: DateTime.tryParse(json['lastUpdated'] as String? ?? '') ?? DateTime.now(),
    isLocked: json['isLocked'] as bool? ?? false,
    repeatSectionId: json['repeatSectionId'] as String?,
  );

  bool get isActive => status == LiveSessionStatus.active;
  bool get isEnded => status == LiveSessionStatus.ended;
}

enum LiveSessionStatus {
  idle,
  active,
  ended,
}
