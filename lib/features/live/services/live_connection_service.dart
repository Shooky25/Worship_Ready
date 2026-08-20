import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/network/band_connect_service.dart';
import '../models/live_member.dart';
import '../models/live_role.dart';

enum LiveConnectionState { disconnected, connecting, connected, error }

class LiveConnectionService {
  final BandConnectService _bandService;

  final StreamController<LiveConnectionState> _stateController =
      StreamController<LiveConnectionState>.broadcast();
  final StreamController<LiveMember> _memberJoinedController =
      StreamController<LiveMember>.broadcast();
  final StreamController<String> _memberLeftController =
      StreamController<String>.broadcast();

  StreamSubscription<NetConnectionState>? _stateSub;
  StreamSubscription<String>? _memberJoinedSub;
  StreamSubscription<String>? _memberLeftSub;

  final Map<String, LiveMember> _trackedMembers = {};
  String? _sessionId;
  LiveConnectionService({BandConnectService? bandService})
      : _bandService = bandService ?? BandConnectService() {
    _stateSub = _bandService.stateStream.listen((s) {
      if (!_stateController.isClosed) {
        _stateController.add(_mapState(s));
      }
    });
    _memberJoinedSub = _bandService.memberJoinedStream.listen((memberId) {
      final member = LiveMember(deviceId: memberId, name: 'Member');
      _trackedMembers[memberId] = member;
      if (!_memberJoinedController.isClosed) {
        _memberJoinedController.add(member);
      }
    });
    _memberLeftSub = _bandService.memberLeftStream.listen((id) {
      _trackedMembers.remove(id);
      if (!_memberLeftController.isClosed) {
        _memberLeftController.add(id);
      }
    });
  }

  LiveConnectionState _mapState(NetConnectionState s) {
    switch (s) {
      case NetConnectionState.disconnected: return LiveConnectionState.disconnected;
      case NetConnectionState.hosting: return LiveConnectionState.connected;
      case NetConnectionState.connecting: return LiveConnectionState.connecting;
      case NetConnectionState.connected: return LiveConnectionState.connected;
      case NetConnectionState.error: return LiveConnectionState.error;
    }
  }

  Stream<LiveConnectionState> get stateStream => _stateController.stream;
  Stream<Map<String, dynamic>> get messageStream => _bandService.messageStream;
  Stream<LiveMember> get memberJoinedStream => _memberJoinedController.stream;
  Stream<String> get memberLeftStream => _memberLeftController.stream;

  LiveConnectionState get state => _mapState(_bandService.state);
  bool get isHost => _bandService.isHost;
  bool get isConnected => _bandService.isConnected;
  int get port => _bandService.boundPort ?? 0;
  String? get sessionId => _sessionId;
  bool get hasServer => _bandService.isHost;

  String? get errorMessage {
    if (_bandService.state == NetConnectionState.error) return 'Connection error';
    return null;
  }

  List<LiveMember> get connectedMembers =>
      List.unmodifiable(_trackedMembers.values);

  Future<bool> startHost() async {
    try {
      await _bandService.startHostServer();
      _sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
      return true;
    } catch (e) {
      debugPrint('LiveConnectionService.startHost error: $e');
      return false;
    }
  }

  Future<bool> joinSession(String host, int port) async {
    try {
      await _bandService.connectToHost(host, port);
      _sessionId = 'session_$host';
      return true;
    } catch (e) {
      debugPrint('LiveConnectionService.joinSession error: $e');
      return false;
    }
  }

  void broadcast(Map<String, dynamic> message) {
    _bandService.broadcast(message);
  }

  void sendToHost(Map<String, dynamic> message) {
    _bandService.sendToHost(message);
  }

  void updateMemberRole(String memberId, LiveRole role) {
    final member = _trackedMembers[memberId];
    if (member != null) {
      _trackedMembers[memberId] = LiveMember(
        deviceId: member.deviceId,
        name: member.name,
        role: role,
      );
    }
  }

  void kickMember(String memberId) {
    _bandService.kickMember(memberId);
    _trackedMembers.remove(memberId);
  }

  void disconnect() {
    _bandService.disconnect();
    _trackedMembers.clear();
    _sessionId = null;
  }

  void dispose() {
    _stateSub?.cancel();
    _memberJoinedSub?.cancel();
    _memberLeftSub?.cancel();
    _bandService.dispose();
    if (!_stateController.isClosed) _stateController.close();
    if (!_memberJoinedController.isClosed) _memberJoinedController.close();
    if (!_memberLeftController.isClosed) _memberLeftController.close();
  }
}
