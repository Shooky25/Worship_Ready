import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../database/dao/songs_dao.dart';
import '../database/dao/setlists_dao.dart';
import '../network/band_connect_service.dart';

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final songsDaoProvider = Provider<SongsDao>((ref) {
  return SongsDao(ref.watch(databaseProvider));
});

final setlistsDaoProvider = Provider<SetlistsDao>((ref) {
  return SetlistsDao(ref.watch(databaseProvider));
});

final setlistsProvider = FutureProvider<List<Setlist>>((ref) {
  return ref.read(setlistsDaoProvider).getAllSetlists();
});

final allSongsProvider = FutureProvider<List<Song>>((ref) {
  return ref.read(songsDaoProvider).getAllSongs();
});

final songSaveVersionProvider = StateProvider<int>((ref) => 0);

final activeStageSetlistIdProvider = StateProvider<int?>((ref) => null);

final currentTabIndexProvider = StateProvider<int>((ref) => 0);

final connectionStateProvider = StateProvider<NetConnectionState>((ref) => NetConnectionState.disconnected);

final connectedMembersCountProvider = StateProvider<int>((ref) => 0);

final pendingSongSharesProvider = StateProvider<List<Map<String, dynamic>>>((ref) => []);

final connectionServiceProvider = Provider.autoDispose<BandConnectService>((ref) {
  final service = BandConnectService();
  service.stateStream.listen((state) {
    ref.read(connectionStateProvider.notifier).state = state;
    if (state == NetConnectionState.disconnected || state == NetConnectionState.error) {
      ref.read(connectedMembersCountProvider.notifier).state = 0;
    }
  });
  service.memberJoinedStream.listen((_) {
    ref.read(connectedMembersCountProvider.notifier).state++;
  });
  service.memberLeftStream.listen((_) {
    final prev = ref.read(connectedMembersCountProvider.notifier).state;
    ref.read(connectedMembersCountProvider.notifier).state =
        prev > 0 ? prev - 1 : 0;
  });
  ref.onDispose(() => service.dispose());
  return service;
});
