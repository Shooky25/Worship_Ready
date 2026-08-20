import 'package:drift/drift.dart';
import '../app_database.dart';

class SongsDao {
  final AppDatabase _db;

  SongsDao(this._db);

  Future<List<Song>> getAllSongs() => _db.select(_db.songs).get();

  Future<Song?> getSongById(int id) {
    return (_db.select(_db.songs)..where((s) => s.id.equals(id))).getSingleOrNull();
  }

  Future<List<Song>> searchSongs(String query) {
    return (_db.select(_db.songs)
      ..where((s) => s.title.like('%$query%') | s.artist.like('%$query%')))
        .get();
  }

  Future<int> insertSong(SongsCompanion song) => _db.into(_db.songs).insert(song);

  Future<void> updateSong(Song song) => _db.update(_db.songs).replace(song);

  Future<void> deleteSong(int id) {
    return (_db.delete(_db.songs)..where((s) => s.id.equals(id))).go();
  }

  Future<void> incrementUsageCount(int songId) async {
    await _db.customUpdate(
      'UPDATE songs SET usage_count = usage_count + 1 WHERE id = ?',
      variables: [Variable(songId)],
    );
  }
}
