import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Songs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 255)();
  TextColumn get artist => text().nullable()();
  TextColumn get musicalKey => text().nullable()();
  IntColumn get defaultBpm => integer().withDefault(const Constant(120))();
  TextColumn get timeSignature => text().withDefault(const Constant('4/4'))();
  IntColumn get barsPerLine => integer().withDefault(const Constant(4))();
  TextColumn get sections => text().withDefault(const Constant('[]'))();
  TextColumn get importedFilePath => text().nullable()();
  TextColumn get backingTrackPath => text().nullable()();
  RealColumn get backingTrackOffset => real().nullable()();
  RealColumn get backingTrackIntroDuration => real().nullable()();
  TextColumn get backingTrackSectionMap => text().nullable()();
  IntColumn get usageCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Setlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get description => text().nullable()();
  IntColumn get songCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class SetlistItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get setlistId => integer().references(Setlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get songId => integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  IntColumn get transpose => integer().withDefault(const Constant(0))();
}

class ServiceFlows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get date => text()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ServiceFlowItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get serviceFlowId => integer().references(ServiceFlows, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  TextColumn get title => text()();
  IntColumn get songId => integer().references(Songs, #id).nullable()();
  IntColumn get durationMinutes => integer().nullable()();
  IntColumn get position => integer()();
  TextColumn get notes => text().nullable()();
  TextColumn get scriptureRef => text().nullable()();
}

class PerformanceLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get songId => integer().references(Songs, #id)();
  IntColumn get setlistId => integer().references(Setlists, #id).nullable()();
  IntColumn get serviceFlowId => integer().references(ServiceFlows, #id).nullable()();
  DateTimeColumn get playedAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get tempoUsed => integer().nullable()();
  TextColumn get keyUsed => text().nullable()();
}

@DriftDatabase(tables: [Songs, Setlists, SetlistItems, ServiceFlows, ServiceFlowItems, PerformanceLog])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(songs, songs.importedFilePath);
      }
      if (from < 3) {
        await m.addColumn(songs, songs.musicalKey);
      }
      if (from < 4) {
        await m.addColumn(songs, songs.usageCount);
      }
      if (from < 5) {
        await m.addColumn(songs, songs.backingTrackPath);
        await m.createTable(serviceFlows);
        await m.createTable(serviceFlowItems);
        await m.createTable(performanceLog);
      }
      if (from < 6) {
        await m.addColumn(songs, songs.backingTrackOffset);
        await m.addColumn(songs, songs.backingTrackIntroDuration);
        await m.addColumn(songs, songs.backingTrackSectionMap);
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'worship_ready_db');
  }
}
