import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';

final serviceFlowsProvider = FutureProvider.autoDispose<List<ServiceFlow>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.serviceFlows).get();
});

final serviceFlowDetailProvider = FutureProvider.autoDispose.family<ServiceFlow?, int>((ref, serviceId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.serviceFlows)..where((s) => s.id.equals(serviceId))).getSingleOrNull();
});

final serviceFlowItemsProvider = FutureProvider.autoDispose.family<List<ServiceFlowItem>, int>((ref, serviceId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.serviceFlowItems)..where((i) => i.serviceFlowId.equals(serviceId))
    ..orderBy([(i) => OrderingTerm.asc(i.position)])).get();
});

final serviceFlowItemsWithSongsProvider = FutureProvider.autoDispose.family<List<_ItemWithSong>, int>((ref, serviceId) async {
  final db = ref.watch(databaseProvider);
  final items = await (db.select(db.serviceFlowItems)..where((i) => i.serviceFlowId.equals(serviceId))
    ..orderBy([(i) => OrderingTerm.asc(i.position)])).get();
  final result = <_ItemWithSong>[];
  for (final item in items) {
    Song? song;
    if (item.songId != null) {
      final songs = await (db.select(db.songs)..where((s) => s.id.equals(item.songId!))).get();
      song = songs.isNotEmpty ? songs.first : null;
    }
    result.add(_ItemWithSong(item: item, song: song));
  }
  return result;
});

class _ItemWithSong {
  final ServiceFlowItem item;
  final Song? song;
  const _ItemWithSong({required this.item, this.song});
}

Future<void> createService(WidgetRef ref, String name, String date) async {
  final db = ref.read(databaseProvider);
  await db.into(db.serviceFlows).insert(ServiceFlowsCompanion.insert(
    name: name,
    date: date,
  ));
  ref.invalidate(serviceFlowsProvider);
}

Future<void> deleteService(WidgetRef ref, int serviceId) async {
  final db = ref.read(databaseProvider);
  await (db.delete(db.serviceFlows)..where((s) => s.id.equals(serviceId))).go();
  ref.invalidate(serviceFlowsProvider);
}

Future<void> addSongToService(WidgetRef ref, int serviceId, int songId, String songTitle) async {
  final db = ref.read(databaseProvider);
  final maxPos = await db.customSelect(
    'SELECT COALESCE(MAX(position), -1) as max_pos FROM service_flow_items WHERE service_flow_id = ?',
    variables: [Variable<int>(serviceId)],
  ).getSingle();
  final nextPos = (maxPos.data['max_pos'] as int) + 1;

  await db.into(db.serviceFlowItems).insert(ServiceFlowItemsCompanion.insert(
    serviceFlowId: serviceId,
    type: 'song',
    title: songTitle,
    songId: Value(songId),
    position: nextPos,
  ));
  ref.invalidate(serviceFlowItemsProvider(serviceId));
}

Future<void> removeItemFromService(WidgetRef ref, int serviceId, int itemId) async {
  final db = ref.read(databaseProvider);
  await (db.delete(db.serviceFlowItems)..where((i) => i.id.equals(itemId))).go();
  ref.invalidate(serviceFlowItemsProvider(serviceId));
}

Future<void> reorderServiceItem(WidgetRef ref, int serviceId, int itemId, int newPosition) async {
  final db = ref.read(databaseProvider);
  await (db.update(db.serviceFlowItems)..where((i) => i.id.equals(itemId)))
    .write(const ServiceFlowItemsCompanion(position: Value(0)));
  await (db.update(db.serviceFlowItems)..where((i) => i.id.equals(itemId)))
    .write(ServiceFlowItemsCompanion(position: Value(newPosition)));
  ref.invalidate(serviceFlowItemsProvider(serviceId));
}
