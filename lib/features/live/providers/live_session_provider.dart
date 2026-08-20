import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/live_session_state.dart';
import '../models/live_command.dart';
import '../models/live_role.dart';
import '../services/live_command_service.dart';
import '../services/live_connection_service.dart';
import '../services/live_revision_manager.dart';
import '../services/live_session_recovery.dart';
import 'live_connection_provider.dart';

typedef StateBroadcastFn = void Function(LiveSessionState state);

final liveCommandServiceProvider = Provider<LiveCommandService>((ref) {
  final svc = LiveCommandService();
  ref.onDispose(() => svc.dispose());
  return svc;
});

final liveRevisionManagerProvider = Provider<LiveRevisionManager>((ref) {
  return LiveRevisionManager();
});

final liveSessionRecoveryProvider = Provider<LiveSessionRecovery>((ref) {
  return LiveSessionRecovery();
});

final liveSessionProvider =
    StateNotifierProvider<LiveSessionNotifier, LiveSessionState>((ref) {
  final commandService = ref.read(liveCommandServiceProvider);
  final revisionManager = ref.read(liveRevisionManagerProvider);
  final recovery = ref.read(liveSessionRecoveryProvider);
  final connectionService = ref.read(liveConnectionProvider);
  return LiveSessionNotifier(
    commandService,
    revisionManager,
    recovery,
    connectionService,
  );
});

class LiveSessionNotifier extends StateNotifier<LiveSessionState> {
  final LiveCommandService _commandService;
  final LiveRevisionManager _revisionManager;
  final LiveSessionRecovery _recovery;
  final LiveConnectionService _connectionService;
  LiveRole _localRole = LiveRole.musician;
  StateBroadcastFn? _onStateChanged;

  LiveSessionNotifier(
    this._commandService,
    this._revisionManager,
    this._recovery,
    this._connectionService,
  ) : super(LiveSessionState(
          sessionId: '',
          hostDeviceId: '',
          status: LiveSessionStatus.idle,
        ));

  LiveRole get localRole => _localRole;
  bool get canControl => _localRole.canControlSection;

  void setBroadcast(StateBroadcastFn fn) {
    _onStateChanged = fn;
  }

  void setRole(LiveRole role) {
    _localRole = role;
  }

  void createSession({int? serviceId}) {
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    state = LiveSessionState(
      sessionId: sessionId,
      serviceId: serviceId,
      hostDeviceId: 'host_$sessionId',
      status: LiveSessionStatus.idle,
    );
    _localRole = LiveRole.host;
    _commandService.init(
      connectionService: _connectionService,
      sessionId: sessionId,
      senderId: state.hostDeviceId,
    );
    _recovery.saveState(state);
    _broadcast();
  }

  void joinSession(String sessionId, String hostDeviceId) {
    state = LiveSessionState(
      sessionId: sessionId,
      hostDeviceId: hostDeviceId,
      status: LiveSessionStatus.active,
    );
    _localRole = LiveRole.musician;
    _commandService.init(
      connectionService: _connectionService,
      sessionId: sessionId,
      senderId: 'client_${DateTime.now().millisecondsSinceEpoch}',
    );
    _broadcast();
  }

  void nextSection(String? currentSectionId, List<String> sectionIds) {
    if (!_localRole.canControlSection) return;
    if (sectionIds.isEmpty || currentSectionId == null) return;
    final idx = sectionIds.indexOf(currentSectionId);
    final nextIdx = (idx + 1) % sectionIds.length;
    _changeSection(
      sectionIds[nextIdx],
      command: LiveCommand.nextSection,
      payload: {'sectionId': sectionIds[nextIdx]},
    );
  }

  void previousSection(String? currentSectionId, List<String> sectionIds) {
    if (!_localRole.canControlSection) return;
    if (sectionIds.isEmpty || currentSectionId == null) return;
    final idx = sectionIds.indexOf(currentSectionId);
    final prevIdx = (idx - 1 + sectionIds.length) % sectionIds.length;
    _changeSection(
      sectionIds[prevIdx],
      command: LiveCommand.previousSection,
      payload: {'sectionId': sectionIds[prevIdx]},
    );
  }

  void jumpToSection(String sectionId) {
    if (!_localRole.canControlSection) return;
    _changeSection(
      sectionId,
      command: LiveCommand.jumpToSection,
      payload: {'sectionId': sectionId},
    );
  }

  void _changeSection(
    String sectionId, {
    LiveCommand? command,
    Map<String, dynamic>? payload,
  }) {
    _revisionManager.incrementLocal();
    state = state.copyWith(
      currentSectionId: sectionId,
      revision: _revisionManager.localRevision,
    );
    if (command != null) {
      _commandService.sendCommand(command, payload: payload);
    }
    _recovery.saveState(state);
    _broadcast();
  }

  void toggleSectionLoop(String? sectionId) {
    if (!_localRole.canControlSection) return;
    final looping = state.repeatSectionId == sectionId;
    state = state.copyWith(
      repeatSectionId: looping ? null : sectionId,
    );
    _commandService.sendCommand(
      LiveCommand.repeatSection,
      payload: {'sectionId': sectionId, 'active': !looping},
    );
    _broadcast();
  }

  void setSong(int songId, int songIndex) {
    if (!_localRole.canNavigateSong) return;
    _revisionManager.incrementLocal();
    state = state.copyWith(
      currentSongId: songId,
      currentSongIndex: songIndex,
      currentSectionId: null,
      revision: _revisionManager.localRevision,
    );
    _commandService.sendCommand(
      LiveCommand.nextSong,
      payload: {'songId': songId, 'songIndex': songIndex},
    );
    _recovery.saveState(state);
    _broadcast();
  }

  void setServiceId(int serviceId) {
    state = state.copyWith(serviceId: serviceId);
  }

  void toggleLock() {
    if (!_localRole.canLockSession) return;
    final locked = !state.isLocked;
    state = state.copyWith(isLocked: locked);
    _commandService.sendCommand(
      locked ? LiveCommand.lockSession : LiveCommand.unlockSession,
    );
    _broadcast();
  }

  void lockSession() {
    if (!_localRole.canLockSession) return;
    state = state.copyWith(isLocked: true);
    _commandService.sendCommand(LiveCommand.lockSession);
    _broadcast();
  }

  void unlockSession() {
    if (!_localRole.canLockSession) return;
    state = state.copyWith(isLocked: false);
    _commandService.sendCommand(LiveCommand.unlockSession);
    _broadcast();
  }

  void endSession() {
    if (!_localRole.canEndSession) return;
    state = state.copyWith(status: LiveSessionStatus.ended);
    _commandService.sendCommand(LiveCommand.endSession);
    _broadcast();
  }

  void startSession() {
    if (!_localRole.canControlSection) return;
    state = state.copyWith(status: LiveSessionStatus.active);
    _broadcast();
  }

  void applyRemoteState(LiveSessionState remote) {
    if (_localRole.canControlSection && remote.status != LiveSessionStatus.ended) {
      return;
    }
    final mergedRevision = remote.revision > state.revision
        ? remote.revision
        : state.revision;
    state = remote.copyWith(revision: mergedRevision);
    _revisionManager.updateRemote(remote.revision);
    _recovery.saveState(state);
    _broadcast();
  }

  void restoreFromRecovery() {
    final saved = _recovery.lastKnownState;
    if (saved != null) {
      state = saved;
    }
  }

  void _broadcast() {
    _onStateChanged?.call(state);
  }
}
