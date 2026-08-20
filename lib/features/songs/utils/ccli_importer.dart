import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';

class CcliImporter {
  static Future<void> showImportDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text('Import from SongSelect', style: TextStyle(color: Colors.white, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'To import from CCLI SongSelect:\n\n'
              '1. Open songs.ccli.com in your browser\n'
              '2. Find your song\n'
              '3. Copy the chord chart text\n'
              '4. Use "Add Song" → paste as ChordPro\n\n'
              'Or type a song name below to search:',
              style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Song title',
                hintStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              final query = Uri.encodeComponent(controller.text);
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(content: Text('Searching for "$query"…\nOpen songs.ccli.com in your browser.')),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Search', style: TextStyle(color: AppTheme.accentGold)),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}
