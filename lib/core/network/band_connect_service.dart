// lib/core/network/band_connect_service.dart
//
// P2P WebSocket connection over WiFi/hotspot.
// One phone becomes the HOST (runs a small WebSocket server on the local
// network / hotspot), the other phones CONNECT as clients using the host's
// IP address (entered manually or scanned from a QR code).
//
// Once connected, any JSON message sent with `broadcast()` is delivered to
// every other device in the session — this is what you use to push
// "load this song" events out to everyone.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';

enum NetConnectionState { disconnected, hosting, connecting, connected, error }

class ConnectedMember {
  final String id;
  final WebSocketChannel socket;
  String name;
  ConnectedMember({required this.id, required this.socket, this.name = 'Member'});
}

class BandConnectService {
  // ---- Public streams the UI can listen to ----
  final _stateController = StreamController<NetConnectionState>.broadcast();
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _memberJoinedController = StreamController<String>.broadcast();
  final _memberLeftController = StreamController<String>.broadcast();

  Stream<NetConnectionState> get stateStream => _stateController.stream;
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  Stream<String> get memberJoinedStream => _memberJoinedController.stream;
  Stream<String> get memberLeftStream => _memberLeftController.stream;

  void Function(Map<String, dynamic>)? onMessageReceived;

  NetConnectionState _state = NetConnectionState.disconnected;
  NetConnectionState get state => _state;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isHost => _server != null;
  bool get isConnected =>
      _state == NetConnectionState.hosting || _state == NetConnectionState.connected;

  // ---- Host-side state ----
  HttpServer? _server;
  final Map<String, ConnectedMember> _members = {};
  int? _boundPort;
  int? get boundPort => _boundPort;
  String? _sessionId;
  String? get sessionId => _sessionId;
  List<ConnectedMember> get connectedMembers => _members.values.toList(growable: false);

  // ---- Client-side state ----
  WebSocketChannel? _clientSocket;
  StreamSubscription? _clientSub;
  Timer? _heartbeatTimer;

  int _memberCounter = 0;
  String _newMemberId() => 'm${DateTime.now().millisecondsSinceEpoch}_${_memberCounter++}';

  void _setState(NetConnectionState s) {
    _state = s;
    _stateController.add(s);
  }

  // ======================================================================
  // HOST
  // ======================================================================

  /// Starts a WebSocket server on the local network/hotspot.
  /// Tries ports [startPort]..[endPort] until one is free.
  /// Returns the (localIp, port) the other devices should connect to.
  Future<(String ip, int port)> startHostServer({
    int startPort = 8080,
    int endPort = 8099,
  }) async {
    final handler = webSocketHandler((WebSocketChannel socket, String? protocol) {
      final id = _newMemberId();
      _members[id] = ConnectedMember(id: id, socket: socket);

      // Tell the new client who they are.
      socket.sink.add(jsonEncode({
        'type': 'SESSION_ACCEPTED',
        'memberId': id,
      }));

      _memberJoinedController.add(id);
      _broadcastMembersUpdate();

      socket.stream.listen(
        (raw) {
          if (raw is! String) return;
          Map<String, dynamic> msg;
          try {
            msg = jsonDecode(raw) as Map<String, dynamic>;
          } catch (_) {
            return;
          }

          if (msg['type'] == 'ping') {
            socket.sink.add(jsonEncode({'type': 'pong'}));
            return;
          }
          if (msg['type'] == 'HELLO' && msg['name'] != null) {
            _members[id]?.name = msg['name'] as String;
            _broadcastMembersUpdate();
          }

          // Tag with sender so the host (and re-broadcast) knows origin.
          msg['senderId'] = msg['senderId'] ?? id;

          // Surface to host app logic.
          _messageController.add(msg);
          onMessageReceived?.call(msg);

          // Host re-broadcasts to every other connected client
          // (mesh-via-star: host is the hub).
          _broadcastRaw(raw, exceptId: id);
        },
        onDone: () {
          _members.remove(id);
          _memberLeftController.add(id);
          _broadcastMembersUpdate();
        },
        onError: (_) {
          _members.remove(id);
          _memberLeftController.add(id);
          _broadcastMembersUpdate();
        },
        cancelOnError: true,
      );
    });

    for (var port = startPort; port <= endPort; port++) {
      try {
        _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
        _boundPort = port;
        break;
      } on SocketException {
        continue; // port taken, try next
      }
    }

    if (_server == null) {
      _setState(NetConnectionState.error);
      throw Exception('No free port found in range $startPort-$endPort');
    }

    final ip = await _localIpAddress();
    _setState(NetConnectionState.hosting);
    return (ip, _boundPort!);
  }

  /// Broadcasts a JSON-serializable message to every connected client.
  /// This is what you call from the host to push "load this song" (or
  /// section/BPM/etc changes) to every other phone in the session.
  void broadcast(Map<String, dynamic> data) {
    final raw = jsonEncode(data);
    if (isHost) {
      _broadcastRaw(raw);
    } else {
      // Client: forward to host, who will re-broadcast to the group.
      sendToHost(data);
    }
  }

  void _broadcastRaw(String raw, {String? exceptId}) {
    for (final m in _members.values) {
      if (m.id == exceptId) continue;
      m.socket.sink.add(raw);
    }
  }

  void _broadcastMembersUpdate() {
    _broadcastRaw(jsonEncode({
      'type': 'MEMBERS_UPDATE',
      'members': _members.values.map((m) => {'id': m.id, 'name': m.name}).toList(),
    }));
  }

  void kickMember(String memberId) {
    final m = _members[memberId];
    if (m == null) return;
    m.socket.sink.add(jsonEncode({'type': 'KICKED'}));
    m.socket.sink.close();
    _members.remove(memberId);
    _broadcastMembersUpdate();
  }

  // ======================================================================
  // CLIENT
  // ======================================================================

  /// Connects to a host at [hostIp]:[port] (found via QR code or typed in
  /// manually — both devices must be on the same WiFi network or the same
  /// hotspot).
  Future<void> connectToHost(String hostIp, int port, {String name = 'Member'}) async {
    _setState(NetConnectionState.connecting);
    try {
      final uri = Uri.parse('ws://$hostIp:$port');
      _clientSocket = IOWebSocketChannel.connect(uri);

      _clientSub = _clientSocket!.stream.listen(
        (raw) {
          if (raw is! String) return;
          Map<String, dynamic> msg;
          try {
            msg = jsonDecode(raw) as Map<String, dynamic>;
          } catch (_) {
            return;
          }

          if (msg['type'] == 'SESSION_ACCEPTED') {
            _setState(NetConnectionState.connected);
            sendToHost({'type': 'HELLO', 'name': name});
            _startHeartbeat();
            return;
          }
          if (msg['type'] == 'pong') return;
          if (msg['type'] == 'KICKED') {
            disconnect();
            return;
          }

          _messageController.add(msg);
          onMessageReceived?.call(msg);
        },
        onDone: () => _setState(NetConnectionState.disconnected),
        onError: (_) => _setState(NetConnectionState.error),
        cancelOnError: true,
      );
    } catch (e) {
      _setState(NetConnectionState.error);
      rethrow;
    }
  }

  void sendToHost(Map<String, dynamic> data) {
    _clientSocket?.sink.add(jsonEncode(data));
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      sendToHost({'type': 'ping'});
    });
  }

  // ======================================================================
  // SHARED
  // ======================================================================

  /// Convenience wrapper matching the spec's naming — sends any sync
  /// payload (e.g. the currently loaded song / section / BPM) to the group.
  void sendSyncEvent(Map<String, dynamic> payload) => broadcast(payload);

  Future<void> disconnect() async {
    _heartbeatTimer?.cancel();
    await _clientSub?.cancel();
    await _clientSocket?.sink.close();
    _clientSocket = null;

    for (final m in _members.values) {
      await m.socket.sink.close();
    }
    _members.clear();
    await _server?.close(force: true);
    _server = null;
    _boundPort = null;

    _setState(NetConnectionState.disconnected);
  }

  Future<String?> getLocalIpAddress() async {
    try {
      return await _localIpAddress();
    } catch (_) {
      return null;
    }
  }

  Future<String> _localIpAddress() async {
    for (final interface in await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    )) {
      for (final addr in interface.addresses) {
        // Prefer typical WiFi/hotspot ranges.
        if (!addr.isLoopback) return addr.address;
      }
    }
    return '127.0.0.1';
  }

  void dispose() {
    disconnect();
    _stateController.close();
    _messageController.close();
    _memberJoinedController.close();
    _memberLeftController.close();
  }
}
