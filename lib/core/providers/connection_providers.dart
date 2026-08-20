// lib/core/providers/connection_providers.dart
//
// Wires BandConnectService into Riverpod, and exposes the "song currently
// loaded on every device" state, plus one method to push a song out to
// the whole group.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/band_connect_service.dart';
import '../../features/sync/models/song_sync_payload.dart';

/// Single shared instance of the connection service for the app's lifetime.
final connectionServiceProvider = Provider<BandConnectService>((ref) {
  final service = BandConnectService();
  ref.onDispose(service.dispose);
  return service;
});

/// Current connection state (disconnected / hosting / connecting / connected).
final connectionStateProvider = StreamProvider<NetConnectionState>((ref) {
  final service = ref.watch(connectionServiceProvider);
  return service.stateStream;
});

/// How many other members are connected.
final connectedMembersCountProvider = StateProvider<int>((ref) => 0);

/// The song that is currently loaded on this device (kept in sync with the
/// group). Every other device's copy of this provider gets updated whenever
/// anyone calls `loadSongForEveryone()`.
final sharedSongProvider = StateProvider<SongSyncPayload?>((ref) => null);

/// Listens to incoming messages and applies `share_song` events to
/// [sharedSongProvider]. Create this once (e.g. in main.dart / app.dart)
/// with `ref.read(songSyncListenerProvider)` so it starts listening.
final songSyncListenerProvider = Provider<void>((ref) {
  final service = ref.watch(connectionServiceProvider);

  final sub = service.messageStream.listen((msg) {
    switch (msg['type']) {
      case 'share_song':
        ref.read(sharedSongProvider.notifier).state = SongSyncPayload.fromJson(msg);
        break;
      case 'MEMBERS_UPDATE':
        final members = (msg['members'] as List?) ?? const [];
        ref.read(connectedMembersCountProvider.notifier).state = members.length;
        break;
    }
  });

  ref.onDispose(sub.cancel);
});

/// Call this from any device — host or client — to load a song on every
/// connected device at once.
void loadSongForEveryone(WidgetRef ref, SongSyncPayload song) {
  ref.read(connectionServiceProvider).broadcast(song.toJson());
  // Reflect it locally too, since broadcast() doesn't echo back to sender.
  ref.read(sharedSongProvider.notifier).state = song;
}
