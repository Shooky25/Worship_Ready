import 'package:drift/drift.dart';
import '../app_database.dart';

class SetlistsDao {
  final AppDatabase _db;

  AppDatabase get db => _db;

  SetlistsDao(this._db);

  Future<List<Setlist>> getAllSetlists() => _db.select(_db.setlists).get();

  Future<Setlist?> getSetlistById(int id) {
    return (_db.select(_db.setlists)..where((s) => s.id.equals(id))).getSingleOrNull();
  }

  Future<SetlistWithSongs?> getSetlistWithSongs(int id) async {
    final setlist = await getSetlistById(id);
    if (setlist == null) return null;

    final items = await (_db.select(_db.setlistItems)
      ..where((i) => i.setlistId.equals(id))
      ..orderBy([(i) => OrderingTerm.asc(i.position)])
    ).get();

    final entries = <SetlistEntry>[];
    for (final item in items) {
      final song = await (_db.select(_db.songs)..where((s) => s.id.equals(item.songId))).getSingleOrNull();
      if (song != null) entries.add(SetlistEntry(item: item, song: song));
    }

    return SetlistWithSongs(setlist: setlist, entries: entries);
  }

  Future<int> insertSetlist(SetlistsCompanion setlist) => _db.into(_db.setlists).insert(setlist);

  Future<void> updateSetlist(Setlist setlist) => _db.update(_db.setlists).replace(setlist);

  Future<void> deleteSetlist(int id) {
    return (_db.delete(_db.setlists)..where((s) => s.id.equals(id))).go();
  }

  Future<void> addSongToSetlist(int setlistId, int songId, int position) {
    return _db.into(_db.setlistItems).insert(
      SetlistItemsCompanion(
        setlistId: Value(setlistId),
        songId: Value(songId),
        position: Value(position),
      ),
    );
  }

  Future<void> removeSongFromSetlist(int setlistId, int songId) {
    return (_db.delete(_db.setlistItems)
      ..where((i) => i.setlistId.equals(setlistId) & i.songId.equals(songId))
    ).go();
  }

  Future<void> reorderSetlistItems(int setlistId, List<int> songIdsInOrder) async {
    await _db.batch((batch) {
      for (var i = 0; i < songIdsInOrder.length; i++) {
        batch.update(
          _db.setlistItems,
          SetlistItemsCompanion(position: Value(i)),
          where: (item) =>
              item.setlistId.equals(setlistId) &
              item.songId.equals(songIdsInOrder[i]),
        );
      }
    });
  }
}

class SetlistEntry {
  final SetlistItem item;
  final Song song;

  SetlistEntry({required this.item, required this.song});
}

class SetlistWithSongs {
  final Setlist setlist;
  final List<SetlistEntry> entries;

  List<Song> get songs => entries.map((e) => e.song).toList();

  SetlistWithSongs({required this.setlist, required this.entries});
}
