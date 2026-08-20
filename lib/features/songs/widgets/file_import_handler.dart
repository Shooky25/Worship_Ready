import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class FileImportHandler {
  static Future<Map<String, String>?> pickAndCopyFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
    );

    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;
    final dir = await getApplicationDocumentsDirectory();
    final songsDir = Directory('${dir.path}/imports');
    if (!await songsDir.exists()) await songsDir.create(recursive: true);

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = file.extension ?? 'pdf';
    final newName = '$timestamp.$ext';
    final newPath = '${songsDir.path}/$newName';

    if (file.path != null) {
      await File(file.path!).copy(newPath);
    }

    return {
      'path': newPath,
      'name': file.name,
    };
  }
}
