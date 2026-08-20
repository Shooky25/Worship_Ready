import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';

final serviceFlowsProvider = FutureProvider<List<ServiceFlow>>((ref) {
  final db = ref.read(databaseProvider);
  return db.select(db.serviceFlows).get();
});

final serviceFlowItemsProvider = FutureProvider.family<List<ServiceFlowItem>, int>((ref, flowId) {
  final db = ref.read(databaseProvider);
  return (db.select(db.serviceFlowItems)
    ..where((i) => i.serviceFlowId.equals(flowId))
    ..orderBy([(i) => OrderingTerm.asc(i.position)])
  ).get();
});

final serviceFlowDaoProvider = Provider<ServiceFlowDao>((ref) {
  return ServiceFlowDao(ref.read(databaseProvider));
});

class ServiceFlowDao {
  final AppDatabase _db;

  ServiceFlowDao(this._db);

  Future<int> createFlow(String name, String date, {String? notes}) async {
    return _db.into(_db.serviceFlows).insert(ServiceFlowsCompanion(
      name: Value(name),
      date: Value(date),
      notes: Value<String?>(notes),
    ));
  }

  Future<void> deleteFlow(int id) async {
    await (_db.delete(_db.serviceFlows)..where((f) => f.id.equals(id))).go();
  }

  Future<void> addItem(int flowId, String type, String title, {int? songId, int? durationMinutes, String? notes, String? scriptureRef}) async {
    final existing = await (_db.select(_db.serviceFlowItems)
      ..where((i) => i.serviceFlowId.equals(flowId))
    ).get();
    final position = existing.length;

    await _db.into(_db.serviceFlowItems).insert(ServiceFlowItemsCompanion(
      serviceFlowId: Value(flowId),
      type: Value(type),
      title: Value(title),
      songId: Value<int?>(songId),
      durationMinutes: Value<int?>(durationMinutes),
      position: Value(position),
      notes: Value<String?>(notes),
      scriptureRef: Value<String?>(scriptureRef),
    ));
  }

  Future<void> removeItem(int itemId) async {
    await (_db.delete(_db.serviceFlowItems)..where((i) => i.id.equals(itemId))).go();
  }

  Future<void> updateItemOrder(int flowId, List<int> itemIds) async {
    for (var i = 0; i < itemIds.length; i++) {
      final itemId = itemIds[i];
      await (_db.update(_db.serviceFlowItems)
        ..where((item) => item.id.equals(itemId))
        ..where((item) => item.serviceFlowId.equals(flowId))
      ).write(ServiceFlowItemsCompanion(position: Value(i)));
    }
  }
}
