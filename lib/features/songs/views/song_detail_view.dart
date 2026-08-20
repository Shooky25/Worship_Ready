import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:drift/drift.dart' show Value;
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../sync/providers/sync_provider.dart';
import '../../../core/services/performance_service.dart';
import '../models/song_models.dart';
import '../utils/chordpro_parser.dart';
import '../widgets/imported_file_viewer.dart';
import '../widgets/backing_track_settings_view.dart';
import 'song_editor_view.dart';
import 'text_song_editor_view.dart';
import '../utils/song_file_format.dart';
import '../../../core/utils/app_page_route.dart';

class SongDetailView extends ConsumerWidget {
  final int songId;

  const SongDetailView({super.key, required this.songId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(songSaveVersionProvider);
    final songsDao = ref.watch(songsDaoProvider);
    return FutureBuilder<Song?>(
      future: songsDao.getSongById(songId),
      builder: (context, snapshot) {
        final song = snapshot.data;
        if (snapshot.connectionState != ConnectionState.done || song == null) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: SectionListSkeleton()),
          );
        }

        final sections = parseSections(song.sections);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            title: Text(song.title, style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimary)),
            actions: [
              IconButton(
                icon: const Icon(Icons.file_download, color: AppColors.textSecondary, size: 20),
                tooltip: 'Export .worship',
                onPressed: () => exportSongToFile(context, song),
              ),
              IconButton(
                icon: const Icon(Icons.share, color: AppColors.textSecondary, size: 20),
                tooltip: 'Share song',
                onPressed: () => _shareSong(context, ref, song),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.edit, color: AppColors.textSecondary, size: 20),
                tooltip: 'Edit song',
                color: AppColors.surface,
                onSelected: (v) {
                  if (v == 'structured') {
                    Navigator.push(context, AppPageRoute(page: SongEditorView(songId: song.id)));
                  } else if (v == 'text') {
                    Navigator.push(context, AppPageRoute(page: TextSongEditorView(songId: song.id)));
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'text', child: Text('Edit as text', style: TextStyle(fontSize: 13))),
                  const PopupMenuItem(value: 'structured', child: Text('Edit (traditional)', style: TextStyle(fontSize: 13))),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: AppColors.error, size: 20),
                onPressed: () { HapticHelper.heavy(); _deleteSong(context, ref, song); },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoHeader(context, ref, song),
                const SizedBox(height: AppSpacing.xxl),
                ...sections.map((section) => _buildSection(context, section)),
                if (song.importedFilePath != null) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  Text('IMPORTED FILE',
                      style: AppTypography.labelMedium.copyWith(color: AppColors.textTertiary, letterSpacing: 0.8)),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    height: 400,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.glassBorder, width: 0.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ImportedFileViewer(filePath: song.importedFilePath!),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl),
                _buildPerformanceHistory(ref),
                const SizedBox(height: 80),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoHeader(BuildContext context, WidgetRef ref, Song song) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.glassBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(song.title, style: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary)),
                    if (song.artist != null && song.artist!.isNotEmpty)
                      Text(song.artist!, style: AppTypography.bodyLarge.copyWith(color: AppColors.textTertiary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _InfoPill(icon: Icons.timer_outlined, label: '${song.defaultBpm} bpm'),
                        const SizedBox(width: 8),
                        _InfoPill(icon: Icons.music_note, label: song.timeSignature),
                        const SizedBox(width: 8),
                        _InfoPill(icon: Icons.view_agenda_outlined, label: '${song.barsPerLine} bars/line'),
                      ],
                    ),
                    if (song.musicalKey != null && song.musicalKey!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _InfoPill(
                          icon: Icons.key_rounded,
                          label: song.musicalKey!,
                          accent: true,
                        ),
                      ),
                    if (song.usageCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Played ${song.usageCount} time${song.usageCount == 1 ? '' : 's'}',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          // Action buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ActionChip(
                icon: Icons.play_circle_outline_rounded,
                label: 'Play in stage',
                color: AppColors.accent,
                onTap: () {
                  ref.read(syncProvider.notifier).playSingleSong(song);
                  ref.read(currentTabIndexProvider.notifier).state = 2;
                },
              ),
              if (song.backingTrackPath != null && song.backingTrackPath!.isNotEmpty)
                _ActionChip(
                  icon: Icons.audiotrack,
                  label: 'Backing track',
                  color: AppColors.success,
                  onTap: () {
                    Navigator.push(context, AppPageRoute(page: BackingTrackSettingsView(song: song)));
                  },
                ),
              _ActionChip(
                icon: Icons.settings_rounded,
                label: 'Track settings',
                onTap: () {
                  Navigator.push(context, AppPageRoute(page: BackingTrackSettingsView(song: song)));
                },
              ),
              _ActionChip(
                icon: Icons.file_upload_outlined,
                label: 'Upload track',
                onTap: () => _pickBackingTrack(context, ref, song),
              ),
              _ActionChip(
                icon: Icons.file_present,
                label: 'ChordPro',
                onTap: () => _importChordPro(context, ref, song),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickBackingTrack(BuildContext context, WidgetRef ref, Song song) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'ogg'],
    );
    if (result == null || result.files.isEmpty || !context.mounted) return;
    final path = result.files.first.path;
    if (path == null) return;
    final updated = song.copyWith(backingTrackPath: Value<String?>(path));
    await ref.read(songsDaoProvider).updateSong(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backing track set: ${result.files.first.name}')),
      );
    }
  }

  Future<void> _importChordPro(BuildContext context, WidgetRef ref, Song song) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result == null || result.files.isEmpty || !context.mounted) return;
    final picked = result.files.first;
    final ext = picked.extension?.toLowerCase();
    final allowed = {'chordpro', 'pro', 'chord', 'cho', 'txt'};
    if (ext == null || !allowed.contains(ext)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select a ChordPro file (.chordpro, .pro, .chord, .cho, .txt)')),
        );
      }
      return;
    }
    final path = picked.path;
    if (path == null) return;

    final file = await _readFile(path);
    if (file == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to read file')));
      }
      return;
    }

    final parsed = parseChordPro(file);
    if (parsed.title.isEmpty && parsed.sections.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not parse ChordPro file')));
      }
      return;
    }

    final sectionsJson = encodeSections(parsed.sections);
    final updated = song.copyWith(
      sections: sectionsJson,
      title: parsed.title.isNotEmpty ? parsed.title : null,
    );
    await ref.read(songsDaoProvider).updateSong(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported "${parsed.title.isNotEmpty ? parsed.title : result.files.first.name}"')),
      );
    }
  }

  Future<String?> _readFile(String path) async {
    try {
      return await File(path).readAsString();
    } catch (_) {
      try {
        final f = await File(path).readAsBytes();
        return String.fromCharCodes(f);
      } catch (e) {
        debugPrint('Could not read file: $e');
        return null;
      }
    }
  }

  Widget _buildPerformanceHistory(WidgetRef ref) {
    final logsAsync = ref.watch(songPerformanceLogProvider(songId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PERFORMANCE HISTORY',
            style: AppTypography.labelMedium.copyWith(color: AppColors.textTertiary, letterSpacing: 0.8)),
        const SizedBox(height: AppSpacing.md),
        logsAsync.when(
          loading: () => const SizedBox(height: 20, child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent))),
          error: (e, _) => Text('Error: $e', style: AppTypography.bodySmall.copyWith(color: AppColors.error)),
          data: (logs) {
            if (logs.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    children: [
                      Icon(Icons.analytics_outlined, size: 40, color: AppColors.textTertiary.withValues(alpha: 0.5)),
                      const SizedBox(height: 12),
                      Text('No performances yet', style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text('Play this song in Stage Mode to log performances',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary), textAlign: TextAlign.center),
                    ],
                  ),
                ),
              );
            }
            return Column(
              children: logs.take(10).map((log) {
                final date = log.playedAt.toIso8601String().split('T').first;
                final tempo = log.tempoUsed != null ? '${log.tempoUsed} bpm' : null;
                final key = log.keyUsed != null && log.keyUsed!.isNotEmpty ? log.keyUsed : null;
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: AppColors.glassBorder, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.play_circle_outline, size: 16, color: AppColors.textTertiary),
                      const SizedBox(width: 10),
                      Text(date, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
                      const Spacer(),
                      if (tempo != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(tempo, style: AppTypography.labelSmall.copyWith(color: AppColors.accent)),
                        ),
                      if (tempo != null && key != null) const SizedBox(width: 6),
                      if (key != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('Key: $key', style: AppTypography.labelSmall.copyWith(color: AppColors.success)),
                        ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSection(BuildContext context, SectionData section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              section.name.isNotEmpty ? section.name : 'Untitled',
              style: AppTypography.labelLarge.copyWith(color: AppColors.accent),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...section.lines.map((line) => _buildLine(line)),
        ],
      ),
    );
  }

  Widget _buildLine(LineData line) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(line.lyrics, style: AppTypography.bodyLarge.copyWith(color: AppColors.textPrimary, height: 1.5)),
          if (line.chords.any((c) => c.isNotEmpty))
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: line.chords.map((c) {
                  return SizedBox(
                    width: 48,
                    child: Text(c, style: AppTypography.bodySmall.copyWith(color: AppColors.success, fontWeight: FontWeight.w600)),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _deleteSong(BuildContext context, WidgetRef ref, Song song) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete song', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
        content: Text('Delete "${song.title}"?', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () { HapticHelper.heavy(); Navigator.pop(ctx, true); },
            child: Text('Delete', style: AppTypography.labelLarge.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await ref.read(songsDaoProvider).deleteSong(song.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Future<void> _shareSong(BuildContext context, WidgetRef ref, Song song) async {
    final connectService = ref.read(connectionServiceProvider);
    if (!connectService.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not connected. Go to the Connect tab first.')),
      );
      return;
    }

    final shareAll = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Share Song', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
        content: Text('Send "${song.title}" to all connected members?', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Share', style: AppTypography.labelLarge.copyWith(color: AppColors.accent)),
          ),
        ],
      ),
    );

    if (shareAll != true || !context.mounted) return;

    final songData = {
      'title': song.title,
      'artist': song.artist,
      'musicalKey': song.musicalKey,
      'defaultBpm': song.defaultBpm,
      'timeSignature': song.timeSignature,
      'barsPerLine': song.barsPerLine,
      'sections': song.sections,
    };

    connectService.sendSyncEvent({'type': 'share_song', 'payload': songData});

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Song shared with connected members'), duration: Duration(seconds: 2)),
      );
    }
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool accent;

  const _InfoPill({required this.icon, required this.label, this.accent = false});

  @override
  Widget build(BuildContext context) {
    final color = accent ? AppColors.accent : AppColors.textTertiary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: AppTypography.labelSmall.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color != null ? c.withValues(alpha: 0.08) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: color != null ? c.withValues(alpha: 0.2) : AppColors.glassBorder,
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: c),
            const SizedBox(width: 6),
            Text(label, style: AppTypography.labelMedium.copyWith(color: c)),
          ],
        ),
      ),
    );
  }
}
