class LiveRevisionManager {
  int _localRevision = 0;
  int _remoteRevision = 0;
  final int _staleThreshold = 3;

  int get localRevision => _localRevision;
  int get remoteRevision => _remoteRevision;
  bool get isSynced => _localRevision == _remoteRevision;
  bool get isBehind => _localRevision < _remoteRevision;
  bool get isStale => (_remoteRevision - _localRevision).abs() >= _staleThreshold;
  bool get needsSync => isBehind || isStale;
  int get gap => _remoteRevision - _localRevision;

  void incrementLocal() {
    _localRevision++;
  }

  void updateRemote(int revision) {
    _remoteRevision = revision;
    if (_remoteRevision > _localRevision) {
      _localRevision = _remoteRevision;
    }
  }

  void syncToRemote(int revision) {
    _remoteRevision = revision;
    _localRevision = revision;
  }

  void reset() {
    _localRevision = 0;
    _remoteRevision = 0;
  }
}
