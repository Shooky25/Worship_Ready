import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/providers.dart';
import '../../sync/providers/sync_provider.dart';
import '../models/live_command.dart';
import '../models/live_session_state.dart';
import '../models/live_member.dart';
import '../models/live_role.dart';
import '../services/live_connection_service.dart';
import '../services/live_command_service.dart';
import 'live_session_provider.dart';
import 'live_members_provider.dart';
import 'live_connection_provider.dart';

final liveSessionBridgeProvider = Provider<LiveSessionBridge>((ref) {
  final notifier = ref.read(liveSessionProvider.notifier);
  final connection = ref.read(liveConnectionProvider);
  final commandService = ref.read(liveCommandServiceProvider);
  final bridge = LiveSessionBridge(notifier, connection, commandService, ref);
  notifier.setBroadcast(bridge.broadcastState);
  ref.onDispose(() => bridge.dispose());
  return bridge;
});

class LiveSessionBridge {
  final LiveSessionNotifier _sessionNotifier;
  final LiveConnectionService _connectionService;
  final LiveCommandService _commandService;
  final Ref _ref;
  StreamSubscription<Map<String, dynamic>>? _messageSub;
  StreamSubscription<LiveConnectionState>? _stateSub;
  StreamSubscription<LiveMember>? _memberJoinedSub;
  StreamSubscription<String>? _memberLeftSub;

  LiveSessionBridge(
    this._sessionNotifier,
    this._connectionService,
    this._commandService,
    this._ref,
  ) {
    _startListening();
    if (_connectionService.state == LiveConnectionState.connected) {
      _onStateChange(LiveConnectionState.connected);
    }
  }

  ProviderSubscription<SyncState>? _syncSub;

  void _startListening() {
    _messageSub = _connectionService.messageStream.listen(_onMessage);
    _stateSub = _connectionService.stateStream.listen(_onStateChange);
    _memberJoinedSub =
        _connectionService.memberJoinedStream.listen(_onMemberJoined);
    _memberLeftSub =
        _connectionService.memberLeftStream.listen(_onMemberLeft);
  }

  void _broadcastSyncState(SyncState syncState) {
    if (!_connectionService.isConnected) return;
    _connectionService.broadcast({
      'type': 'SYNC_STATE',
      'payload': syncState.toJson(),
    });
  }

  void _onMemberJoined(LiveMember member) {
    if (_connectionService.isHost) {
      _ref.read(liveMembersProvider.notifier).addMember(member);
      _broadcastMembersUpdate();
    }
  }

  void _onMemberLeft(String deviceId) {
    if (_connectionService.isHost) {
      _ref.read(liveMembersProvider.notifier).removeMember(deviceId);
      _broadcastMembersUpdate();
    }
  }

  void _broadcastMembersUpdate() {
    if (!_connectionService.isConnected) return;
    final members = _connectionService.connectedMembers;
    _connectionService.broadcast({
      'type': 'MEMBERS_UPDATE',
      'payload': members.map((m) => m.toJson()).toList(),
    });
  }

  void _onMessage(Map<String, dynamic> msg) {
    final type = msg['type'] as String?;
    if (type == null) return;

    switch (type) {
      case 'SESSION_STATE':
        final payload = msg['payload'] as Map<String, dynamic>?;
        if (payload != null) {
          try {
            final remoteState = LiveSessionState.fromJson(payload);
            _sessionNotifier.applyRemoteState(remoteState);
            _syncToSyncNotifier(remoteState);
          } catch (e) {
            // ignore malformed state
          }
        }
        break;

      case 'SYNC_STATE':
        final payload = msg['payload'] as Map<String, dynamic>?;
        if (payload != null) {
          try {
            if (payload.containsKey('sections') ||
                payload.containsKey('songTitle')) {
              _ref.read(syncProvider.notifier).applyRemoteState(payload);
            }
          } catch (e) {
            // ignore malformed state
          }
        }
        break;

      case 'COMMAND':
        _handleIncomingCommand(msg);
        break;

      case 'SYNC_REQUEST':
        _handleSyncRequest(msg);
        break;

      case 'SESSION_ENDED':
        _ref.read(syncProvider.notifier).setLiveSessionMode(false);
        _sessionNotifier.endSession();
        break;

      case 'SESSION_LOCKED':
        _sessionNotifier.applyRemoteState(
          _ref.read(liveSessionProvider).copyWith(isLocked: true),
        );
        break;

      case 'SESSION_UNLOCKED':
        _sessionNotifier.applyRemoteState(
          _ref.read(liveSessionProvider).copyWith(isLocked: false),
        );
        break;

      case 'MEMBERS_UPDATE':
        final memberPayload = msg['payload'] as List<dynamic>?;
        if (memberPayload != null) {
          try {
            final members = memberPayload
                .map((m) => LiveMember.fromJson(m as Map<String, dynamic>))
                .toList();
            _ref.read(liveMembersProvider.notifier).clear();
            for (final m in members) {
              _ref.read(liveMembersProvider.notifier).addMember(m);
            }
          } catch (e) {
            debugPrint('LiveSessionBridge MEMBERS_UPDATE error: $e');
          }
        }
        break;

      case 'KICK_MEMBER':
        if (_connectionService.isHost) {
          final targetId = msg['payload'] as String?;
          if (targetId != null) {
            _connectionService.kickMember(targetId);
          }
        }
        break;

      case 'KICKED':
        _ref.read(syncProvider.notifier).setLiveSessionMode(false);
        _sessionNotifier.endSession();
        _connectionService.disconnect();
        break;

      case 'share_song':
        final payload = msg['payload'] as Map<String, dynamic>?;
        if (payload != null) {
          try {
            if (_connectionService.isHost) {
              _connectionService.broadcast({
                'type': 'share_song',
                'payload': payload,
              });
            }
            final pending = List<Map<String, dynamic>>.from(
              _ref.read(pendingSongSharesProvider),
            );
            pending.add(payload);
            _ref.read(pendingSongSharesProvider.notifier).state = pending;
          } catch (e) {
            debugPrint('LiveSessionBridge share_song error: $e');
          }
        }
        break;
    }
  }

  void _handleIncomingCommand(Map<String, dynamic> msg) {
    if (_sessionNotifier.localRole.canControlSection) return;

    final senderId = msg['senderId'] as String?;
    if (senderId != null && senderId != _ref.read(liveSessionProvider).hostDeviceId) {
      return;
    }

    final commandName = msg['command'] as String?;
    final command = LiveCommandX.fromWire(commandName ?? '');
    if (command == null) return;

    final payload = msg['payload'] as Map<String, dynamic>?;
    final sectionIds = <String>[];
    final currentSectionId =
        _ref.read(liveSessionProvider).currentSectionId;

    switch (command) {
      case LiveCommand.nextSection:
        _sessionNotifier.nextSection(currentSectionId, sectionIds);
        break;
      case LiveCommand.previousSection:
        _sessionNotifier.previousSection(currentSectionId, sectionIds);
        break;
      case LiveCommand.jumpToSection:
        final sectionId = payload?['sectionId'] as String?;
        if (sectionId != null) {
          _sessionNotifier.jumpToSection(sectionId);
        }
        break;
      case LiveCommand.nextSong:
        final songId = payload?['songId'] as int?;
        final songIndex = payload?['songIndex'] as int?;
        if (songId != null && songIndex != null) {
          _sessionNotifier.setSong(songId, songIndex);
        }
        break;
      case LiveCommand.previousSong:
      case LiveCommand.restartSong:
        break;
      case LiveCommand.repeatSection:
        _sessionNotifier.toggleSectionLoop(
          payload?['sectionId'] as String?,
        );
        break;
      case LiveCommand.lockSession:
        _sessionNotifier.applyRemoteState(
          _ref.read(liveSessionProvider).copyWith(isLocked: true),
        );
        break;
      case LiveCommand.unlockSession:
        _sessionNotifier.applyRemoteState(
          _ref.read(liveSessionProvider).copyWith(isLocked: false),
        );
        break;
      case LiveCommand.endSession:
        _sessionNotifier.endSession();
        break;
      case LiveCommand.syncRequest:
        break;
      case LiveCommand.hello:
      case LiveCommand.joinSession:
      case LiveCommand.leaveSession:
        break;
    }
  }

  void _handleSyncRequest(Map<String, dynamic> msg) {
    if (!_connectionService.isHost) return;
    _connectionService.broadcast({
      'type': 'SESSION_STATE',
      'payload': _ref.read(liveSessionProvider).toJson(),
    });
    _connectionService.broadcast({
      'type': 'SYNC_STATE',
      'payload': _ref.read(syncProvider).toJson(),
    });
  }

  void _onStateChange(LiveConnectionState state) {
    if (state == LiveConnectionState.disconnected) {
      _syncSub?.close();
      _syncSub = null;
      _sessionNotifier.endSession();
    } else if (state == LiveConnectionState.connected) {
      _ref.read(syncProvider.notifier).setLiveSessionMode(true);
      _syncSub?.close();
      _syncSub = _ref.listen(syncProvider, _onSyncStateChange);
      _requestSync();
    }
  }

  void _onSyncStateChange(SyncState? prev, SyncState next) {
    if (!_connectionService.isConnected) return;
    if (!_connectionService.isHost) return;
    if (prev != null && (
      prev.syncRevision == next.syncRevision &&
      prev.activeSectionIndex == next.activeSectionIndex &&
      prev.activeLineIndex == next.activeLineIndex &&
      prev.isPlaying == next.isPlaying &&
      prev.currentBpm == next.currentBpm &&
      prev.songTitle == next.songTitle &&
      prev.sectionLoopId == next.sectionLoopId
    )) return;
    _broadcastSyncState(next);
  }

  void _requestSync() {
    if (_connectionService.isHost) return;
    _connectionService.sendToHost({
      'type': 'SYNC_REQUEST',
      'sessionId': _ref.read(liveSessionProvider).sessionId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  bool get isConnected => _connectionService.isConnected;

  void broadcastState(LiveSessionState state) {
    if (!_connectionService.isConnected) return;
    _connectionService.broadcast({
      'type': 'SESSION_STATE',
      'payload': state.toJson(),
    });
  }

  void broadcastShareSong(Map<String, dynamic> songData) {
    if (!_connectionService.isConnected) return;
    _connectionService.broadcast({
      'type': 'share_song',
      'payload': songData,
    });
  }

  void _syncToSyncNotifier(LiveSessionState sessionState) {
    final syncNotifier = _ref.read(syncProvider.notifier);
    final currentState = _ref.read(syncProvider);
    if (sessionState.currentSectionId != null &&
        currentState.sections.isNotEmpty) {
      final idx = currentState.sections
          .indexWhere((s) => s.id == sessionState.currentSectionId);
      if (idx >= 0 && idx != currentState.activeSectionIndex) {
        syncNotifier.setActiveSection(idx);
      }
    }
  }

  void dispose() {
    _messageSub?.cancel();
    _stateSub?.cancel();
    _memberJoinedSub?.cancel();
    _memberLeftSub?.cancel();
    _syncSub?.close();
  }
}
