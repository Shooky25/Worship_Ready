import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:drift/drift.dart' show Value;
import '../../../core/database/app_database.dart';

class SongFileFormat {
  static const _format = 'worship_ready';
  static const _version = 1;

  static Map<String, dynamic> encode(Song song) {
    return {
      'format': _format,
      'version': _version,
      'song': {
        'title': song.title,
        'artist': song.artist,
        'musicalKey': song.musicalKey,
        'defaultBpm': song.defaultBpm,
        'timeSignature': song.timeSignature,
        'barsPerLine': song.barsPerLine,
        'sections': song.sections,
        'backingTrackOffset': song.backingTrackOffset,
        'backingTrackIntroDuration': song.backingTrackIntroDuration,
        'backingTrackSectionMap': song.backingTrackSectionMap,
        'usageCount': song.usageCount,
      },
    };
  }

  static Map<String, dynamic>? decode(String content) {
    try {
      final data = jsonDecode(content) as Map<String, dynamic>;
      if (data['format'] != _format) return null;
      return data['song'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  static SongsCompanion songDataToCompanion(Map<String, dynamic> songData) {
    return SongsCompanion.insert(
      title: songData['title'] as String? ?? 'Untitled',
      artist: Value<String?>(
        (songData['artist'] as String?)?.isNotEmpty == true
            ? songData['artist'] as String
            : null,
      ),
      musicalKey: Value<String?>(
        (songData['musicalKey'] as String?)?.isNotEmpty == true
            ? songData['musicalKey'] as String
            : null,
      ),
      defaultBpm: Value<int>(songData['defaultBpm'] as int? ?? 120),
      timeSignature: Value<String>(songData['timeSignature'] as String? ?? '4/4'),
      barsPerLine: Value<int>(songData['barsPerLine'] as int? ?? 4),
      sections: Value<String>(songData['sections'] as String? ?? '[]'),
      backingTrackOffset: Value<double?>(
        (songData['backingTrackOffset'] as num?)?.toDouble(),
      ),
      backingTrackIntroDuration: Value<double?>(
        (songData['backingTrackIntroDuration'] as num?)?.toDouble(),
      ),
      backingTrackSectionMap: Value<String?>(
        songData['backingTrackSectionMap'] as String?,
      ),
    );
  }

  static SongsCompanion parseFile(String content) {
    final songData = decode(content);
    if (songData == null) {
      throw FormatException('Invalid .worship file');
    }
    return songDataToCompanion(songData);
  }
}

Future<String?> exportSongToFile(BuildContext context, Song song) async {
  final defaultName = song.title.replaceAll(RegExp(r'[^\w\s-]'), '');
  final controller = TextEditingController(text: defaultName);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF12151E),
      title: const Text('Save .worship file', style: TextStyle(color: Colors.white, fontSize: 16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('File name', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Song name',
              hintStyle: const TextStyle(color: Color(0xFF64748B)),
              suffixText: '.worship',
              suffixStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFEAB308)),
              ),
            ),
            onSubmitted: (_) => Navigator.pop(ctx, true),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Save', style: TextStyle(color: Color(0xFFEAB308))),
        ),
      ],
    ),
  );

  if (confirmed != true) return null;

  final fileName = controller.text.trim();
  if (fileName.isEmpty) return null;
  controller.dispose();

  final data = SongFileFormat.encode(song);
  final json = const JsonEncoder.withIndent('  ').convert(data);
  final bytes = utf8.encode(json);

  try {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save "$fileName.worship"',
      fileName: '$fileName.worship',
      type: FileType.any,
      bytes: bytes,
    );
    if (path != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved as ${path.split('/').last}')),
        );
      }
    }
    return path;
  } catch (_) {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName.worship');
    await file.writeAsBytes(bytes);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved as $fileName.worship')),
      );
    }
    return file.path;
  }
}

Future<SongsCompanion?> importSongFromFile(BuildContext context) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.any,
    dialogTitle: 'Select a .worship file',
  );
  if (result == null || result.files.isEmpty) return null;

  final picked = result.files.first;
  final ext = picked.extension?.toLowerCase();
  if (ext != 'worship') {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a .worship file')),
      );
    }
    return null;
  }

  final path = picked.path;
  if (path == null) return null;

  try {
    final content = await File(path).readAsString();
    return SongFileFormat.parseFile(content);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error importing: $e')),
      );
    }
    return null;
  }
}
