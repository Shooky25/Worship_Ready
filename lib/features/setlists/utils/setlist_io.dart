import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:drift/drift.dart';
import '../../../core/database/dao/setlists_dao.dart';
import '../../../core/database/app_database.dart';

class SetlistIO {
  static Future<String?> _pickFile({required bool save}) async {
    if (save) {
      final dir = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Choose export folder',
      );
      if (dir == null) return null;
      return '$dir/worship_ready_backup.json';
    } else {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Import backup',
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return null;
      return result.files.single.path;
    }
  }

  static Future<String?> exportAll(SetlistsDao dao) async {
    final path = await _pickFile(save: true);
    if (path == null) return null;

    final db = dao.db;
    final setlists = await db.select(db.setlists).get();
    final allSongs = await db.select(db.songs).get();
    final flows = await db.select(db.serviceFlows).get();
    final allLogs = await (db.select(db.performanceLog)
      ..orderBy([(l) => OrderingTerm.desc(l.playedAt)])
    ).get();

    final data = <String, dynamic>{
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'songs': allSongs.map((s) => {
        'title': s.title,
        'artist': s.artist,
        'musicalKey': s.musicalKey,
        'defaultBpm': s.defaultBpm,
        'timeSignature': s.timeSignature,
        'barsPerLine': s.barsPerLine,
        'sections': s.sections,
        'usageCount': s.usageCount,
      }).toList(),
      'setlists': await Future.wait(setlists.map((sl) async {
        final items = await (db.select(db.setlistItems)
          ..where((i) => i.setlistId.equals(sl.id))
          ..orderBy([(i) => OrderingTerm.asc(i.position)])
        ).get();
        return {
          'name': sl.name,
          'description': sl.description,
          'items': items.map((item) => {
            'songTitle': allSongs.where((s) => s.id == item.songId).firstOrNull?.title ?? 'Unknown',
            'transpose': item.transpose,
            'position': item.position,
          }).toList(),
        };
      }).toList()),
      'serviceFlows': flows.map((f) => {
        'name': f.name,
        'date': f.date,
        'notes': f.notes,
      }).toList(),
      'performanceLog': allLogs.map((l) => {
        'songId': l.songId,
        'setlistId': l.setlistId,
        'playedAt': l.playedAt.toIso8601String(),
        'tempoUsed': l.tempoUsed,
        'keyUsed': l.keyUsed,
      }).toList(),
    };

    final json = const JsonEncoder.withIndent('  ').convert(data);
    await File(path).writeAsString(json);
    return path;
  }

  static Future<int?> importAll(SetlistsDao dao) async {
    final path = await _pickFile(save: false);
    if (path == null) return null;

    final db = dao.db;
    final content = await File(path).readAsString();
    final json = jsonDecode(content) as Map<String, dynamic>;
    final version = json['version'] as int? ?? 1;
    var importedCount = 0;

    // Import songs
    final songsList = json['songs'] as List<dynamic>? ?? [];
    final songTitleToId = <String, int>{};
    for (final sd in songsList) {
      final s = sd as Map<String, dynamic>;
      final title = s['title'] as String? ?? 'Untitled';
      final existing = await (db.select(db.songs)
        ..where((s) => s.title.equals(title))
      ).get();
      if (existing.isEmpty) {
        final id = await db.into(db.songs).insert(SongsCompanion.insert(
          title: title,
          artist: Value<String?>((s['artist'] as String?)?.isEmpty == true ? null : s['artist'] as String?),
          musicalKey: Value<String?>((s['musicalKey'] as String?)?.isEmpty == true ? null : s['musicalKey'] as String?),
          defaultBpm: Value(s['defaultBpm'] as int? ?? 120),
          timeSignature: Value(s['timeSignature'] as String? ?? '4/4'),
          barsPerLine: Value(s['barsPerLine'] as int? ?? 4),
          sections: Value(s['sections'] as String? ?? '[]'),
          usageCount: Value(s['usageCount'] as int? ?? 0),
        ));
        songTitleToId[title] = id;
      } else {
        songTitleToId[title] = existing.first.id;
      }
      importedCount++;
    }

    // Import setlists
    final setlistsList = json['setlists'] as List<dynamic>? ?? [];
    for (final sd in setlistsList) {
      final s = sd as Map<String, dynamic>;
      final name = s['name'] as String;
      final items = s['items'] as List<dynamic>? ?? [];

      final setlistId = await db.into(db.setlists).insert(
        SetlistsCompanion.insert(name: name),
      );

      for (final item in items) {
        final i = item as Map<String, dynamic>;
        final songTitle = i['songTitle'] as String;
        final songId = songTitleToId[songTitle];
        if (songId == null) continue;

        await db.into(db.setlistItems).insert(
          SetlistItemsCompanion.insert(
            setlistId: setlistId,
            songId: songId,
            position: i['position'] as int? ?? 0,
            transpose: Value(i['transpose'] as int? ?? 0),
          ),
        );
      }
      importedCount++;
    }

    // Import service flows (version 2+)
    if (version >= 2) {
      final flowsList = json['serviceFlows'] as List<dynamic>? ?? [];
      for (final fd in flowsList) {
        final f = fd as Map<String, dynamic>;
        await db.into(db.serviceFlows).insert(ServiceFlowsCompanion(
          name: Value(f['name'] as String),
          date: Value(f['date'] as String),
          notes: Value<String?>(f['notes'] as String?),
        ));
      }
    }

    return importedCount;
  }
}
