import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Variable, OrderingTerm;
import '../database/app_database.dart';
import '../providers/providers.dart';

final performanceLogProvider = FutureProvider<List<PerformanceLogData>>((ref) {
  final db = ref.read(databaseProvider);
  return (db.select(db.performanceLog)
    ..orderBy([(l) => OrderingTerm.desc(l.playedAt)])
    ..limit(100)
  ).get();
});

final songPerformanceLogProvider = FutureProvider.family<List<PerformanceLogData>, int>((ref, songId) {
  final db = ref.read(databaseProvider);
  return (db.select(db.performanceLog)
    ..where((l) => l.songId.equals(songId))
    ..orderBy([(l) => OrderingTerm.desc(l.playedAt)])
    ..limit(50)
  ).get();
});

class PerformanceService {
  final AppDatabase _db;

  PerformanceService(this._db);

  Future<void> logPlay(int songId, {int? setlistId, int? serviceFlowId, int? tempo, String? key}) async {
    await _db.customInsert(
      'INSERT INTO performance_log (song_id, setlist_id, service_flow_id, played_at, tempo_used, key_used) '
      'VALUES (?, ?, ?, datetime("now"), ?, ?)',
      variables: [
        Variable<int>(songId),
        Variable<int>(setlistId),
        Variable<int>(serviceFlowId),
        Variable<int>(tempo),
        Variable<String>(key),
      ],
    );
  }
}

final performanceServiceProvider = Provider<PerformanceService>((ref) {
  return PerformanceService(ref.read(databaseProvider));
});
