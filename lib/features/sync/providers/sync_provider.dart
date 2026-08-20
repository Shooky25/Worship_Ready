import 'dart:async';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/dao/setlists_dao.dart';
import '../../../core/providers/providers.dart';
import '../../../core/audio/metronome_engine.dart';
import '../../../core/audio/pad_synthesizer.dart';
import '../../../core/network/band_connect_service.dart';
import '../../../main.dart' show audioHandler;
import '../../songs/models/song_models.dart';

enum BandRole { leader, member, disconnected }

class SyncState {
  final BandRole role;
  final bool isPlaying;
  final bool isCountIn;
  final int countInRemaining;
  final int currentBpm;
  final String timeSignature;
  final int? activeSetlistId;
  final int? activeSongId;
  final String? songKey;
  final int activeSectionIndex;
  final int activeLineIndex;
  final double lineProgress;
  final double beatProgress;
  final int currentBeat;
  final String? sectionLoopId;
  final int transpose;
  final List<SectionData> sections;
  final String? errorMessage;
  final bool scrollMode;
  final double fontSize;
  final bool lyricsOnly;
  final double backingTrackVolume;
  final double backingTrackSpeed;
  final bool showVisualBeat;
  final double scrollSpeedMultiplier;
  final bool metronomeMuted;
  final String? songTitle;
  final String? songArtist;
  final int syncRevision;

  const SyncState({
    this.role = BandRole.disconnected,
    this.isPlaying = false,
    this.isCountIn = false,
    this.countInRemaining = 4,
    this.scrollMode = false,
    this.fontSize = 28.0,
    this.lyricsOnly = false,
    this.backingTrackVolume = 0.5,
    this.backingTrackSpeed = 1.0,
    this.showVisualBeat = true,
    this.scrollSpeedMultiplier = 1.0,
    this.metronomeMuted = false,
    this.currentBpm = 120,
    this.timeSignature = '4/4',
    this.activeSetlistId,
    this.activeSongId,
    this.songKey,
    this.activeSectionIndex = 0,
    this.activeLineIndex = 0,
    this.lineProgress = 0.0,
    this.beatProgress = 0.0,
    this.currentBeat = 0,
    this.sectionLoopId,
    this.transpose = 0,
    this.sections = const [],
    this.errorMessage,
    this.songTitle,
    this.songArtist,
    this.syncRevision = 0,
  });

  SectionData? get activeSection =>
    activeSectionIndex < sections.length ? sections[activeSectionIndex] : null;

  LineData? get activeLine =>
    activeSection != null && activeLineIndex < activeSection!.lines.length
        ? activeSection!.lines[activeLineIndex]
        : null;

  bool get hasSections => sections.isNotEmpty;

  SyncState copyWith({
    BandRole? role,
    bool? isPlaying,
    bool? isCountIn,
    int? countInRemaining,
    double? fontSize,
    int? currentBpm,
    bool? scrollMode,
    bool? lyricsOnly,
    double? backingTrackVolume,
    double? backingTrackSpeed,
    bool? showVisualBeat,
    double? scrollSpeedMultiplier,
    bool? metronomeMuted,
    String? timeSignature,
    int? activeSetlistId,
    int? activeSongId,
    String? songKey,
    String? songTitle,
    String? songArtist,
    int? activeSectionIndex,
    int? activeLineIndex,
    double? lineProgress,
    double? beatProgress,
    int? currentBeat,
    String? sectionLoopId,
    int? transpose,
    List<SectionData>? sections,
    String? errorMessage,
    int? syncRevision,
    bool clearError = false,
  }) {
    return SyncState(
      role: role ?? this.role,
      isPlaying: isPlaying ?? this.isPlaying,
      isCountIn: isCountIn ?? this.isCountIn,
      countInRemaining: countInRemaining ?? this.countInRemaining,
      scrollMode: scrollMode ?? this.scrollMode,
      fontSize: fontSize ?? this.fontSize,
      lyricsOnly: lyricsOnly ?? this.lyricsOnly,
      backingTrackVolume: backingTrackVolume ?? this.backingTrackVolume,
      backingTrackSpeed: backingTrackSpeed ?? this.backingTrackSpeed,
      showVisualBeat: showVisualBeat ?? this.showVisualBeat,
      scrollSpeedMultiplier: scrollSpeedMultiplier ?? this.scrollSpeedMultiplier,
      metronomeMuted: metronomeMuted ?? this.metronomeMuted,
      currentBpm: currentBpm ?? this.currentBpm,
      timeSignature: timeSignature ?? this.timeSignature,
      activeSetlistId: activeSetlistId ?? this.activeSetlistId,
      activeSongId: activeSongId ?? this.activeSongId,
      songKey: songKey ?? this.songKey,
      songTitle: songTitle ?? this.songTitle,
      songArtist: songArtist ?? this.songArtist,
      activeSectionIndex: activeSectionIndex ?? this.activeSectionIndex,
      activeLineIndex: activeLineIndex ?? this.activeLineIndex,
      lineProgress: lineProgress ?? this.lineProgress,
      beatProgress: beatProgress ?? this.beatProgress,
      currentBeat: currentBeat ?? this.currentBeat,
      sectionLoopId: sectionLoopId ?? this.sectionLoopId,
      transpose: transpose ?? this.transpose,
      sections: sections ?? this.sections,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      syncRevision: syncRevision ?? this.syncRevision,
    );
  }

  Map<String, dynamic> toJson() => {
    'role': role.index,
    'isPlaying': isPlaying,
    'isCountIn': isCountIn,
    'currentBpm': currentBpm,
    'timeSignature': timeSignature,
    'activeSetlistId': activeSetlistId,
    'activeSongId': activeSongId,
    'songKey': songKey,
    'songTitle': songTitle,
    'songArtist': songArtist,
    'activeSectionIndex': activeSectionIndex,
    'activeLineIndex': activeLineIndex,
    'lineProgress': lineProgress,
    'beatProgress': beatProgress,
    'currentBeat': currentBeat,
    'sectionLoopId': sectionLoopId,
    'transpose': transpose,
    'sections': sections.map((s) => s.toJson()).toList(),
    'scrollMode': scrollMode,
    'fontSize': fontSize,
    'lyricsOnly': lyricsOnly,
    'backingTrackVolume': backingTrackVolume,
    'backingTrackSpeed': backingTrackSpeed,
    'showVisualBeat': showVisualBeat,
    'scrollSpeedMultiplier': scrollSpeedMultiplier,
    'metronomeMuted': metronomeMuted,
    'syncRevision': syncRevision,
  };

  factory SyncState.fromJson(Map<String, dynamic> json) => SyncState(
    role: BandRole.values[json['role'] as int? ?? 0],
    isPlaying: json['isPlaying'] as bool? ?? false,
    isCountIn: json['isCountIn'] as bool? ?? false,
    currentBpm: json['currentBpm'] as int? ?? 120,
    timeSignature: json['timeSignature'] as String? ?? '4/4',
    activeSetlistId: json['activeSetlistId'] as int?,
    activeSongId: json['activeSongId'] as int?,
    songKey: json['songKey'] as String?,
    songTitle: json['songTitle'] as String?,
    songArtist: json['songArtist'] as String?,
    activeSectionIndex: json['activeSectionIndex'] as int? ?? 0,
    activeLineIndex: json['activeLineIndex'] as int? ?? 0,
    lineProgress: (json['lineProgress'] as num?)?.toDouble() ?? 0.0,
    beatProgress: (json['beatProgress'] as num?)?.toDouble() ?? 0.0,
    currentBeat: json['currentBeat'] as int? ?? 0,
    sectionLoopId: json['sectionLoopId'] as String?,
    transpose: json['transpose'] as int? ?? 0,
    sections: (json['sections'] as List<dynamic>?)
        ?.map((e) => SectionData.fromJson(e as Map<String, dynamic>))
        .toList() ?? [],
    scrollMode: json['scrollMode'] as bool? ?? false,
    fontSize: (json['fontSize'] as num?)?.toDouble() ?? 28.0,
    lyricsOnly: json['lyricsOnly'] as bool? ?? false,
    backingTrackVolume: (json['backingTrackVolume'] as num?)?.toDouble() ?? 0.5,
    backingTrackSpeed: (json['backingTrackSpeed'] as num?)?.toDouble() ?? 1.0,
    showVisualBeat: json['showVisualBeat'] as bool? ?? true,
    scrollSpeedMultiplier: (json['scrollSpeedMultiplier'] as num?)?.toDouble() ?? 1.0,
    metronomeMuted: json['metronomeMuted'] as bool? ?? false,
    syncRevision: json['syncRevision'] as int? ?? 0,
  );
}

class SyncNotifier extends StateNotifier<SyncState> {
  final SetlistsDao _setlistsDao;
  final BandConnectService? _connectService;
  final MetronomeEngine _metronome;
  final AudioPlayer _padPlayer;
  final AudioPlayer _backingTrackPlayer;
  String? _currentBackingTrackPath;
  List<SectionTimestamp> _sectionTimestamps = [];
  double _trackOffset = 0.0;

  List<SetlistEntry> _entries = [];
  Timer? _progressTimer;
  DateTime _lineStartTime = DateTime.now();
  int _songIndex = 0;
  bool _disposed = false;
  bool _hasCountedCurrentSong = false;
  bool _isBroadcasting = false;
  int _mediaSessionUpdateCounter = 0;

  SyncNotifier(this._setlistsDao, [this._connectService])
      : _metronome = MetronomeEngine(),
        _padPlayer = AudioPlayer(),
        _backingTrackPlayer = AudioPlayer(),
        super(const SyncState()) {
    _initMetronome();
    _initPad();
    _metronome.onTick = _onMetronomeTick;
  }

  Future<void> _initMetronome() async {
    await _metronome.init();
  }

  Future<void> _initPad() async {
    await _padPlayer.setVolume(0.15);
    _padPlayer.setLoopMode(LoopMode.one);
    _backingTrackPlayer.setLoopMode(LoopMode.off);
  }

  void _updateMediaSession() {
    try {
      audioHandler.setMediaItem(
        title: state.songTitle ?? 'WorshipReady',
        artist: state.songArtist,
      );
    } catch (_) {}
  }

  void _updatePlaybackState() {
    try {
      audioHandler.setPlaybackState(
        isPlaying: state.isPlaying,
        position: _backingTrackPlayer.position,
        duration: _backingTrackPlayer.duration,
      );
    } catch (_) {}
  }

  void _notifyStopped() {
    try {
      audioHandler.notifyStopped();
    } catch (_) {}
  }

  Future<void> _startPad() async {
    final key = state.songKey;
    if (key == null || key.isEmpty) return;
    try {
      final source = await PadSynthesizer.createPadSource(key);
      await _padPlayer.setAudioSource(source);
      await _padPlayer.play();
    } catch (e) {
      // Pad synthesis failed - non-critical, continue without pad
    }
  }

  void _stopPad() {
    _padPlayer.stop();
  }

  Future<void> loadBackingTrack(String? path) async {
    await _backingTrackPlayer.stop();
    _currentBackingTrackPath = path;
    if (path == null || path.isEmpty) return;
    try {
      await _backingTrackPlayer.setAudioSource(
        AudioSource.uri(Uri.file(path)),
      );
      await _backingTrackPlayer.setVolume(state.backingTrackVolume);
      // Seek to offset if loading a specific path (fresh load)
      if (_trackOffset > 0) {
        await _backingTrackPlayer.seek(
          Duration(milliseconds: (_trackOffset * 1000).round()),
        );
      }
    } catch (e) {
      state = state.copyWith(errorMessage: 'Could not load backing track');
    }
  }

  Future<void> startBackingTrack() async {
    if (_currentBackingTrackPath == null) return;
    try {
      if (_trackOffset > 0) {
        await _backingTrackPlayer.seek(
          Duration(milliseconds: (_trackOffset * 1000).round()),
        );
      }
      await _backingTrackPlayer.play();
    } catch (e) {
      state = state.copyWith(errorMessage: 'Could not play backing track');
    }
  }

  void stopBackingTrack() {
    _backingTrackPlayer.stop();
  }

  void setBackingTrackVolume(double volume) {
    state = state.copyWith(backingTrackVolume: volume.clamp(0.0, 1.0));
    _backingTrackPlayer.setVolume(volume.clamp(0.0, 1.0));
  }

  Future<void> setBackingTrackSpeed(double speed) async {
    final clamped = speed.clamp(0.25, 2.0);
    state = state.copyWith(backingTrackSpeed: clamped);
    try {
      await _backingTrackPlayer.setSpeed(clamped);
    } catch (_) {}
  }

  Song? get currentSong {
    if (_entries.isEmpty || _songIndex >= _entries.length) return null;
    return _entries[_songIndex].song;
  }

  Song? get nextSongPreview {
    final nextIndex = _songIndex + 1;
    if (nextIndex >= _entries.length) return null;
    return _entries[nextIndex].song;
  }

  SetlistEntry? get currentEntry {
    if (_entries.isEmpty || _songIndex >= _entries.length) return null;
    return _entries[_songIndex];
  }

  double get _lineDurationMs {
    final bpm = state.currentBpm;
    final beatsPerBar = int.tryParse(state.timeSignature.split('/').first) ?? 4;
    final barsPerLine = currentSong?.barsPerLine ?? 4;
    final base = barsPerLine * beatsPerBar * 60000.0 / bpm;
    return base / state.scrollSpeedMultiplier;
  }

  void _onMetronomeTick(int beat) {
    if (_disposed) return;
    state = state.copyWith(currentBeat: beat, beatProgress: 0.0);
    _broadcastIfLeader();
  }

  void _broadcastIfLeader() {
    if (_isBroadcasting || _disposed) return;
    final svc = _connectService;
    if (svc == null || !svc.isConnected || !svc.isHost) return;
    _isBroadcasting = true;
    try {
      svc.sendSyncEvent({
        'type': 'sync_state',
        'payload': state.toJson(),
      });
    } catch (_) {}
    _isBroadcasting = false;
  }

  void applyRemoteState(Map<String, dynamic> json) {
    if (_disposed || state.role == BandRole.leader) return;
    final remote = SyncState.fromJson(json);
    if (remote.isPlaying) {
      _metronome.stop();
      _progressTimer?.cancel();
      state = remote;
    } else {
      _progressTimer?.cancel();
      _metronome.stop();
      state = remote;
    }
  }

  void setRole(BandRole role) {
    state = state.copyWith(role: role);
  }

  void setLiveSessionMode(bool enabled) {
    if (enabled) {
      state = state.copyWith(role: BandRole.leader);
    } else {
      state = state.copyWith(role: BandRole.disconnected);
    }
  }

  void setActiveSection(int sectionIndex) {
    if (sectionIndex < 0 || sectionIndex >= state.sections.length) return;
    state = state.copyWith(
      activeSectionIndex: sectionIndex,
      activeLineIndex: 0,
      lineProgress: 0.0,
      beatProgress: 0.0,
    );
    _broadcastIfLeader();
  }

  void loadSongPlaylist(List<Song> songs) {
    _entries = songs.map((song) {
      final item = SetlistItem(
        id: 0,
        setlistId: 0,
        songId: song.id,
        position: songs.indexOf(song),
        transpose: 0,
      );
      return SetlistEntry(song: song, item: item);
    }).toList();
    _songIndex = 0;
    _hasCountedCurrentSong = false;
    _loadSongSections();
    state = state.copyWith(
      activeSetlistId: null,
      activeSongId: currentSong?.id,
      songKey: currentSong?.musicalKey,
      songTitle: currentSong?.title,
      songArtist: currentSong?.artist,
      currentBpm: currentSong?.defaultBpm ?? 120,
      timeSignature: currentSong?.timeSignature ?? '4/4',
      activeSectionIndex: 0,
      activeLineIndex: 0,
      lineProgress: 0.0,
      beatProgress: 0.0,
    );
    _updateMediaSession();
    _broadcastIfLeader();
  }

  Future<void> loadSetlist(int setlistId) async {
    final result = await _setlistsDao.getSetlistWithSongs(setlistId);
    if (result == null) {
      state = state.copyWith(errorMessage: 'Setlist not found');
      return;
    }
    _entries = result.entries;
    _songIndex = 0;
    _hasCountedCurrentSong = false;
    _loadSongSections();
    state = state.copyWith(
      activeSetlistId: setlistId,
      activeSongId: currentSong?.id,
      songKey: currentSong?.musicalKey,
      songTitle: currentSong?.title,
      songArtist: currentSong?.artist,
      activeSectionIndex: 0,
      activeLineIndex: 0,
      lineProgress: 0.0,
      beatProgress: 0.0,
      currentBpm: currentSong?.defaultBpm ?? 120,
      timeSignature: currentSong?.timeSignature ?? '4/4',
      transpose: currentEntry?.item.transpose ?? 0,
      errorMessage: null,
      isPlaying: false,
    );
    _updateMediaSession();
    _broadcastIfLeader();
  }

  Future<void> playSingleSong(Song song) async {
    _entries = [
      SetlistEntry(
        item: SetlistItem(
          id: -1, setlistId: -1, songId: song.id,
          position: 0, transpose: 0,
        ),
        song: song,
      ),
    ];
    _songIndex = 0;
    _hasCountedCurrentSong = false;
    _loadSongSections();
    state = state.copyWith(
      activeSetlistId: -1,
      activeSongId: song.id,
      songKey: song.musicalKey,
      songTitle: song.title,
      songArtist: song.artist,
      currentBpm: song.defaultBpm,
      timeSignature: song.timeSignature,
      activeSectionIndex: 0,
      activeLineIndex: 0,
      lineProgress: 0.0,
      beatProgress: 0.0,
      transpose: 0,
      errorMessage: null,
      scrollMode: true,
      isPlaying: false,
    );
    _updateMediaSession();
    startScrollPlayback();
  }

  void _loadSongSections() {
    final song = currentSong;
    if (song == null) {
      state = state.copyWith(sections: []);
      return;
    }
    try {
      state = state.copyWith(sections: parseSections(song.sections));
    } catch (_) {
      state = state.copyWith(sections: []);
    }
    _sectionTimestamps = parseSectionTimestamps(song.backingTrackSectionMap);
    _trackOffset = song.backingTrackOffset ?? 0.0;
    loadBackingTrack(song.backingTrackPath);
  }

  void nextSong() {
    if (_entries.isEmpty) return;
    if (state.isPlaying) stopPlayback();
    _songIndex = (_songIndex + 1) % _entries.length;
    _hasCountedCurrentSong = false;
    _loadSongSections();
    state = state.copyWith(
      activeSongId: currentSong?.id,
      songKey: currentSong?.musicalKey,
      songTitle: currentSong?.title,
      songArtist: currentSong?.artist,
      currentBpm: currentSong?.defaultBpm ?? 120,
      timeSignature: currentSong?.timeSignature ?? '4/4',
      activeSectionIndex: 0,
      activeLineIndex: 0,
      lineProgress: 0.0,
      beatProgress: 0.0,
      transpose: currentEntry?.item.transpose ?? 0,
    );
    _updateMediaSession();
    _broadcastIfLeader();
  }

  void prevSong() {
    if (_entries.isEmpty) return;
    if (state.isPlaying) stopPlayback();
    _songIndex = (_songIndex - 1 + _entries.length) % _entries.length;
    _hasCountedCurrentSong = false;
    _loadSongSections();
    state = state.copyWith(
      activeSongId: currentSong?.id,
      songKey: currentSong?.musicalKey,
      songTitle: currentSong?.title,
      songArtist: currentSong?.artist,
      currentBpm: currentSong?.defaultBpm ?? 120,
      timeSignature: currentSong?.timeSignature ?? '4/4',
      activeSectionIndex: 0,
      activeLineIndex: 0,
      lineProgress: 0.0,
      beatProgress: 0.0,
      transpose: currentEntry?.item.transpose ?? 0,
    );
    _updateMediaSession();
    _broadcastIfLeader();
  }

  int _countInRemaining = 0;

  void togglePlayback() {
    if (state.isPlaying) {
      stopPlayback();
    } else if (state.isCountIn) {
      stopPlayback();
    } else {
      startScrollPlayback();
    }
  }

  void startScrollPlayback() {
    if (!state.hasSections) return;
    _lineStartTime = DateTime.now();
    _countCurrentSong();
    unawaited(_startPad());
    WakelockPlus.enable();
    state = state.copyWith(isPlaying: true, isCountIn: false, countInRemaining: 0, lineProgress: 0.0, beatProgress: 0.0);
    _updateMediaSession();
    _updatePlaybackState();
    _startProgressUpdates();
    _broadcastIfLeader();
  }

  void startCountIn() {
    if (!state.hasSections) return;
    _countInRemaining = 4;
    _metronome.configure(state.currentBpm, state.timeSignature);
    _metronome.onTick = (_) {
      if (_disposed) return;
      _countInRemaining--;
      if (_countInRemaining <= 0) {
        _metronome.onTick = null;
        _beginPlayback();
        return;
      }
      if (!_disposed) {
        state = state.copyWith(countInRemaining: _countInRemaining);
        _broadcastIfLeader();
      }
    };
    _metronome.start();
    state = state.copyWith(isCountIn: true, countInRemaining: 4, isPlaying: false);
    _broadcastIfLeader();
  }

  void _beginPlayback() {
    if (!state.hasSections) return;
    _metronome.onTick = null;
    _lineStartTime = DateTime.now();
    _countCurrentSong();
    unawaited(_startPad());
    unawaited(startBackingTrack());
    WakelockPlus.enable();
    state = state.copyWith(isPlaying: true, isCountIn: false, countInRemaining: 0, lineProgress: 0.0, beatProgress: 0.0);
    _updateMediaSession();
    _updatePlaybackState();
    _startProgressUpdates();
    _broadcastIfLeader();
  }

  void startPlayback() {
    if (!state.hasSections) return;
    _metronome.onTick = null;
    _metronome.configure(state.currentBpm, state.timeSignature);
    _lineStartTime = DateTime.now();
    _countCurrentSong();
    unawaited(_startPad());
    unawaited(startBackingTrack());
    _metronome.start();
    WakelockPlus.enable();
    state = state.copyWith(isPlaying: true, isCountIn: false, countInRemaining: 0, lineProgress: 0.0, beatProgress: 0.0);
    _updateMediaSession();
    _updatePlaybackState();
    _startProgressUpdates();
    _broadcastIfLeader();
  }

  void _countCurrentSong() {
    if (_hasCountedCurrentSong) return;
    _hasCountedCurrentSong = true;
    final songId = state.activeSongId;
    if (songId != null) {
      _setlistsDao.db.customUpdate(
        'UPDATE songs SET usage_count = usage_count + 1 WHERE id = ?',
        variables: [Variable(songId)],
      );
      final setlistId = state.activeSetlistId;
      _setlistsDao.db.customInsert(
        'INSERT INTO performance_log (song_id, setlist_id, played_at, tempo_used, key_used) '
        'VALUES (?, ?, datetime("now"), ?, ?)',
        variables: [
          Variable<int>(songId),
          Variable<int>(setlistId != null && setlistId > 0 ? setlistId : null),
          Variable<int>(state.currentBpm),
          Variable<String>(state.songKey),
        ],
      );
    }
  }

  void stopPlayback() {
    _metronome.stop();
    _metronome.onTick = null;
    _progressTimer?.cancel();
    _progressTimer = null;
    _countInRemaining = 0;
    _stopPad();
    stopBackingTrack();
    WakelockPlus.disable();
    state = state.copyWith(
      isPlaying: false,
      isCountIn: false,
      countInRemaining: 0,
      lineProgress: 0.0,
      beatProgress: 0.0,
      currentBeat: 0,
      activeSectionIndex: 0,
      activeLineIndex: 0,
      sections: [],
      activeSetlistId: null,
      activeSongId: null,
      songKey: null,
      songTitle: null,
      songArtist: null,
      sectionLoopId: null,
    );
    _notifyStopped();
    _broadcastIfLeader();
  }

  void _startProgressUpdates() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      _updateProgress();
    });
  }

  /// Returns the current audio playback position in ms, accounting for offset.
  /// Returns null if no backing track is loaded.
  double? _audioPositionMs() {
    if (_currentBackingTrackPath == null) return null;
    final pos = _backingTrackPlayer.position;
    if (pos.inMilliseconds <= 0) return null;
    return pos.inMilliseconds.toDouble() - (_trackOffset * 1000);
  }

  void _updateProgress() {
    if (_disposed || !state.isPlaying) return;

    _mediaSessionUpdateCounter++;
    if (_mediaSessionUpdateCounter % 60 == 0) {
      _updatePlaybackState();
    }

    final audioMs = _audioPositionMs();

    if (audioMs != null && _sectionTimestamps.isNotEmpty) {
      _syncFromAudioPosition(audioMs);
      return;
    }

    // Fallback: timer-based progress (used in scroll mode or without track)
    _timerBasedProgress();
  }

  void _syncFromAudioPosition(double audioMs) {
    final sorted = List<MapEntry<String, double>>.from(
      _sectionTimestamps.map((t) => MapEntry(t.sectionId, t.timestamp * 1000)),
    )..sort((a, b) => a.value.compareTo(b.value));

    // Find the section we should be on
    String? bestSectionId;
    double sectionStartMs = 0;
    double sectionEndMs = double.infinity;
    for (var i = sorted.length - 1; i >= 0; i--) {
      if (audioMs >= sorted[i].value) {
        bestSectionId = sorted[i].key;
        sectionStartMs = sorted[i].value;
        sectionEndMs = i + 1 < sorted.length ? sorted[i + 1].value : double.infinity;
        break;
      }
    }
    if (bestSectionId == null) return;

    int? newSectionIndex;
    for (var i = 0; i < state.sections.length; i++) {
      if (state.sections[i].id == bestSectionId) {
        newSectionIndex = i;
        break;
      }
    }
    if (newSectionIndex == null) return;

    final section = state.sections[newSectionIndex];
    if (section.lines.isEmpty) return;

    final elapsedInSection = (audioMs - sectionStartMs).clamp(0.0, double.infinity);
    final sectionDuration = sectionEndMs.isFinite
        ? sectionEndMs - sectionStartMs
        : _lineDurationMs * section.lines.length;

    final lineDurationMs = section.lines.length > 0
        ? sectionDuration / section.lines.length
        : _lineDurationMs;

    final rawLineIndex = lineDurationMs > 0 ? elapsedInSection / lineDurationMs : 0.0;
    final lineIndex = rawLineIndex.floor().clamp(0, section.lines.length - 1);
    final lineProg = lineDurationMs > 0
        ? ((elapsedInSection % lineDurationMs) / lineDurationMs).clamp(0.0, 1.0)
        : 0.0;

    state = state.copyWith(
      activeSectionIndex: newSectionIndex,
      activeLineIndex: lineIndex,
      lineProgress: lineProg,
    );
    _broadcastIfLeader();

    // Check if we need to advance to the next song when past all sections
    if (newSectionIndex >= state.sections.length - 1 &&
        lineIndex >= section.lines.length - 1 &&
        lineProg >= 0.95) {
      final hasNext = _songIndex + 1 < _entries.length;
      if (hasNext) {
        nextSong();
        _beginPlayback();
      } else {
        stopPlayback();
      }
    }
  }

  void _timerBasedProgress() {
    final elapsed = DateTime.now().difference(_lineStartTime).inMilliseconds.toDouble();
    final totalMs = _lineDurationMs;
    if (totalMs <= 0) return;

    // When backing track is playing but no section timestamps, snap line start
    // to audio position periodically to prevent drift.
    final audioMs = _audioPositionMs();
    if (audioMs != null) {
      final expectedMs = elapsed;
      final driftMs = (audioMs - _trackOffset * 1000) - expectedMs;
      if (driftMs.abs() > 200) {
        _lineStartTime = DateTime.now().subtract(
          Duration(milliseconds: (audioMs - _trackOffset * 1000).round().clamp(0, 9999999)),
        );
      }
    }

    final progress = (elapsed / totalMs).clamp(0.0, 1.0);

    final totalBeats = (currentSong?.barsPerLine ?? 4) *
        (int.tryParse(state.timeSignature.split('/').first) ?? 4);
    final beatDur = totalBeats > 0 ? totalMs / totalBeats : 16.0;
    final bProgress = (elapsed % beatDur) / beatDur;

    state = state.copyWith(lineProgress: progress, beatProgress: bProgress);
    _broadcastIfLeader();

    if (progress >= 1.0) {
      _advanceToNextLine();
    }

    if (_sectionTimestamps.isNotEmpty && _currentBackingTrackPath != null) {
      _checkBackingTrackSection();
    }
  }

  void _checkBackingTrackSection() {
    final pos = _backingTrackPlayer.position;
    if (pos.inMilliseconds <= 0) return;
    final posMs = pos.inMilliseconds.toDouble();

    final sorted = List<MapEntry<String, double>>.from(
      _sectionTimestamps.map((t) => MapEntry(t.sectionId, t.timestamp * 1000)),
    )..sort((a, b) => a.value.compareTo(b.value));

    String? bestSectionId;
    for (final entry in sorted.reversed) {
      if (posMs >= entry.value) {
        bestSectionId = entry.key;
        break;
      }
    }
    if (bestSectionId == null) return;

    int? newIndex;
    for (var i = 0; i < state.sections.length; i++) {
      if (state.sections[i].id == bestSectionId) {
        newIndex = i;
        break;
      }
    }

    if (newIndex != null && newIndex != state.activeSectionIndex) {
      state = state.copyWith(
        activeSectionIndex: newIndex,
        activeLineIndex: 0,
        lineProgress: 0.0,
      );
      _lineStartTime = DateTime.now();
      _broadcastIfLeader();
    }
  }

  void _advanceToNextLine() {
    if (!state.hasSections) return;

    final section = state.sections[state.activeSectionIndex];
    final nextLine = state.activeLineIndex + 1;

    if (state.sectionLoopId == section.id && nextLine >= section.lines.length) {
      state = state.copyWith(activeLineIndex: 0, lineProgress: 0.0, beatProgress: 0.0);
      _lineStartTime = DateTime.now();
      _broadcastIfLeader();
      return;
    }

    if (nextLine < section.lines.length) {
      state = state.copyWith(activeLineIndex: nextLine, lineProgress: 0.0, beatProgress: 0.0);
      _lineStartTime = DateTime.now();
      _broadcastIfLeader();
      return;
    }

    final nextSection = state.activeSectionIndex + 1;
    if (nextSection < state.sections.length) {
      state = state.copyWith(
        activeSectionIndex: nextSection,
        activeLineIndex: 0,
        lineProgress: 0.0,
        beatProgress: 0.0,
      );
      _lineStartTime = DateTime.now();
      _broadcastIfLeader();
      return;
    }

    final hasNext = _songIndex + 1 < _entries.length;
    if (hasNext) {
      nextSong();
      startPlayback();
    } else {
      stopPlayback();
    }
  }

  void setBpm(int bpm) {
    final clamped = bpm.clamp(40, 300);
    state = state.copyWith(currentBpm: clamped);
    if (state.isPlaying || state.isCountIn) {
      _metronome.configure(clamped, state.timeSignature);
      if (state.isPlaying) {
        _lineStartTime = DateTime.now();
        state = state.copyWith(lineProgress: 0.0, beatProgress: 0.0);
      }
    }
    _broadcastIfLeader();
  }

  void toggleScrollMode() {
    final wasPlaying = state.isPlaying;
    if (wasPlaying) stopPlayback();
    PadSynthesizer.clearCache();
    state = state.copyWith(scrollMode: !state.scrollMode);
    _broadcastIfLeader();
  }

  void toggleLyricsOnly() {
    state = state.copyWith(lyricsOnly: !state.lyricsOnly);
    _broadcastIfLeader();
  }

  void toggleVisualBeat() {
    state = state.copyWith(showVisualBeat: !state.showVisualBeat);
    _broadcastIfLeader();
  }

  void setScrollSpeed(double factor) {
    state = state.copyWith(scrollSpeedMultiplier: factor.clamp(0.25, 3.0));
    _broadcastIfLeader();
  }

  void toggleMetronomeMute() {
    state = state.copyWith(metronomeMuted: !state.metronomeMuted);
    _broadcastIfLeader();
  }

  void setFontSize(double size) {
    state = state.copyWith(fontSize: size.clamp(14.0, 56.0));
    _broadcastIfLeader();
  }

  void adjustBpm(int delta) {
    setBpm(state.currentBpm + delta);
  }

  void setTranspose(int semitones) {
    state = state.copyWith(transpose: semitones.clamp(-12, 12));
    _broadcastIfLeader();
  }

  void toggleSectionLoop(String? sectionId) {
    if (state.sectionLoopId == sectionId) {
      state = state.copyWith(sectionLoopId: null);
    } else {
      state = state.copyWith(sectionLoopId: sectionId);
    }
    _broadcastIfLeader();
  }

  void jumpToSection(int index) {
    if (index < 0 || index >= state.sections.length) return;
    final wasPlaying = state.isPlaying;
    if (wasPlaying) stopPlayback();
    state = state.copyWith(
      activeSectionIndex: index,
      activeLineIndex: 0,
      lineProgress: 0.0,
      beatProgress: 0.0,
    );
    _lineStartTime = DateTime.now();
    if (wasPlaying) startPlayback();
    _broadcastIfLeader();
  }

  void jumpToLine(int lineIndex) {
    final section = state.activeSection;
    if (section == null || lineIndex < 0 || lineIndex >= section.lines.length) return;
    final wasPlaying = state.isPlaying;
    if (wasPlaying) stopPlayback();
    state = state.copyWith(activeLineIndex: lineIndex, lineProgress: 0.0, beatProgress: 0.0);
    _lineStartTime = DateTime.now();
    if (wasPlaying) startPlayback();
    _broadcastIfLeader();
  }

  @override
  void dispose() {
    _disposed = true;
    _metronome.dispose();
    _padPlayer.dispose();
    _backingTrackPlayer.dispose();
    _progressTimer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }
}

final syncProvider = StateNotifierProvider<SyncNotifier, SyncState>((ref) {
  final setlistsDao = ref.read(setlistsDaoProvider);
  final connectService = ref.read(connectionServiceProvider);
  final notifier = SyncNotifier(setlistsDao, connectService);

  connectService.onMessageReceived = (message) {
    final type = message['type'] as String?;
    if (type == 'sync_state') {
      final payload = message['payload'] as Map<String, dynamic>?;
      if (payload != null) {
        notifier.applyRemoteState(payload);
      }
    } else if (type == 'share_song') {
      final payload = message['payload'] as Map<String, dynamic>?;
      if (payload != null) {
        try {
          final pending = List<Map<String, dynamic>>.from(
            ref.read(pendingSongSharesProvider),
          );
          pending.add(payload);
          ref.read(pendingSongSharesProvider.notifier).state = pending;
        } catch (_) {}
      }
    }
  };

  return notifier;
});
