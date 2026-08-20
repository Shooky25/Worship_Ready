import 'dart:async';
import '../models/live_command.dart';
import 'live_connection_service.dart';

class LiveCommandService {
  int _revision = 0;

  final StreamController<LiveCommand> _commandController =
      StreamController<LiveCommand>.broadcast();

  LiveConnectionService? _connectionService;
  String? _sessionId;
  String? _senderId;

  Stream<LiveCommand> get commandStream => _commandController.stream;
  int get currentRevision => _revision;

  void init({
    required LiveConnectionService connectionService,
    required String sessionId,
    required String senderId,
  }) {
    _connectionService = connectionService;
    _sessionId = sessionId;
    _senderId = senderId;
  }

  void sendCommand(LiveCommand command, {Map<String, dynamic>? payload}) {
    _revision++;
    _commandController.add(command);

    final msg = <String, dynamic>{
      'type': 'COMMAND',
      'command': command.wireName,
      if (payload != null) 'payload': payload,
      'sessionId': _sessionId,
      'revision': _revision,
      'timestamp': DateTime.now().toIso8601String(),
      'senderId': _senderId,
    };

    _connectionService?.broadcast(msg);
  }

  void sendEvent(LiveEventType event, {Map<String, dynamic>? payload}) {
    _revision++;

    final msg = <String, dynamic>{
      'type': event.wireName,
      if (payload != null) 'payload': payload,
      'sessionId': _sessionId,
      'revision': _revision,
      'timestamp': DateTime.now().toIso8601String(),
      'senderId': _senderId,
    };

    _connectionService?.broadcast(msg);
  }

  void sendToHost(Map<String, dynamic> message) {
    _connectionService?.sendToHost(message);
  }

  void reset() {
    _revision = 0;
  }

  void dispose() {
    _commandController.close();
  }
}

enum LiveEventType {
  sessionAccepted,
  sessionState,
  sectionChanged,
  songChanged,
  memberJoined,
  memberLeft,
  sessionLocked,
  sessionUnlocked,
  sessionEnded,
  syncResponse,
}

extension LiveEventTypeX on LiveEventType {
  String get wireName {
    switch (this) {
      case LiveEventType.sessionAccepted:
        return 'SESSION_ACCEPTED';
      case LiveEventType.sessionState:
        return 'SESSION_STATE';
      case LiveEventType.sectionChanged:
        return 'SECTION_CHANGED';
      case LiveEventType.songChanged:
        return 'SONG_CHANGED';
      case LiveEventType.memberJoined:
        return 'MEMBER_JOINED';
      case LiveEventType.memberLeft:
        return 'MEMBER_LEFT';
      case LiveEventType.sessionLocked:
        return 'SESSION_LOCKED';
      case LiveEventType.sessionUnlocked:
        return 'SESSION_UNLOCKED';
      case LiveEventType.sessionEnded:
        return 'SESSION_ENDED';
      case LiveEventType.syncResponse:
        return 'SYNC_RESPONSE';
    }
  }

  static LiveEventType? fromWire(String name) {
    return LiveEventType.values.where((e) => e.wireName == name).firstOrNull;
  }
}
