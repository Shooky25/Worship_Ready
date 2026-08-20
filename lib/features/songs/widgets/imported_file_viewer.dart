import 'dart:io';
import 'package:flutter/material.dart';

class ImportedFileViewer extends StatelessWidget {
  final String filePath;

  const ImportedFileViewer({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    final ext = filePath.split('.').last.toLowerCase();

    if (['png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp'].contains(ext)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(filePath),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildPlaceholder('Could not load image'),
        ),
      );
    }

    if (ext == 'pdf') {
      return _buildPlaceholder(
        'PDF preview not available on this platform.\n'
        'Use "Edit" to transcribe the chart manually.',
      );
    }

    return _buildPlaceholder('Unsupported file type: .$ext');
  }

  Widget _buildPlaceholder(String message) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
