import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/widgets/shimmer.dart';
import '../../../core/widgets/tap_spring.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/app_page_route.dart';
import '../models/song_models.dart';
import '../utils/chordpro_parser.dart';
import '../utils/ccli_importer.dart';
import '../widgets/song_list_tile.dart';
import '../widgets/file_import_handler.dart';
import 'song_detail_view.dart';
import 'text_song_editor_view.dart';
import '../utils/song_file_format.dart';

final _searchQueryProvider = StateProvider<String>((ref) => '');
final _activeFilterProvider = StateProvider<String>((ref) => 'All');

class SongsTab extends ConsumerWidget {
  const SongsTab({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _importFile(BuildContext context, WidgetRef ref) async {
    final result = await FileImportHandler.pickAndCopyFile();
    if (result == null || !context.mounted) return;
    final dao = ref.read(songsDaoProvider);
    await dao.insertSong(SongsCompanion.insert(
      title: result['name']!.replaceAll(RegExp(r'\.[^.]+$'), ''),
      importedFilePath: Value(result['path']),
    ));
    ref.invalidate(_songsProvider);
  }

  Future<void> _importWorshipFile(BuildContext context, WidgetRef ref) async {
    final companion = await importSongFromFile(context);
    if (companion == null || !context.mounted) return;
    final dao = ref.read(songsDaoProvider);
    final title = companion.title.value;
    final existing = await dao.searchSongs(title);
    if (existing.any((s) => s.title == title)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"$title" already exists')),
        );
      }
      return;
    }
    await dao.insertSong(companion);
    if (context.mounted) {
      ref.invalidate(_songsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported "$title"')),
      );
    }
  }

  Future<void> _batchImport(BuildContext context, WidgetRef ref) async {
    final dir = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Select folder with ChordPro files',
    );
    if (dir == null || !context.mounted) return;
    final dirObj = Directory(dir);
    final files = dirObj.listSync(recursive: true).whereType<File>().where((f) {
      final ext = f.path.split('.').last.toLowerCase();
      return ['chordpro', 'pro', 'chord', 'cho', 'txt'].contains(ext);
    }).toList();
    if (files.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No ChordPro files found')),
        );
      }
      return;
    }
    final dao = ref.read(songsDaoProvider);
    var imported = 0;
    var skipped = 0;
    for (final file in files) {
      try {
        final content = await file.readAsString();
        final parsed = parseChordPro(content);
        if (parsed.sections.isEmpty && parsed.title.isEmpty) { skipped++; continue; }
        final title = parsed.title.isNotEmpty ? parsed.title : file.path.split('/').last.replaceAll(RegExp(r'\.[^.]+$'), '');
        final existing = await dao.searchSongs(title);
        if (existing.any((s) => s.title == title)) { skipped++; continue; }
        await dao.insertSong(SongsCompanion.insert(
          title: title,
          artist: Value<String?>(parsed.artist.isEmpty ? null : parsed.artist),
          musicalKey: Value<String?>(parsed.key?.isEmpty == true ? null : parsed.key),
          sections: Value(encodeSections(parsed.sections)),
          defaultBpm: const Value(120),
          timeSignature: const Value('4/4'),
          barsPerLine: const Value(4),
        ));
        imported++;
      } catch (_) { skipped++; }
    }
    if (context.mounted) {
      ref.invalidate(_songsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported $imported songs${skipped > 0 ? ', $skipped skipped' : ''}')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(_searchQueryProvider);
    final activeFilter = ref.watch(_activeFilterProvider);
    final songsAsync = ref.watch(_songsProvider);
    final songCount = songsAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // ── Hero Header ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.md, AppSpacing.pageHorizontal, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text('Songs', style: AppTypography.displayLarge.copyWith(color: AppColors.textPrimary)),
                            const Spacer(),
                            if (songCount > 0)
                              Text(
                                '$songCount songs',
                                style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Floating Search ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.lg, AppSpacing.pageHorizontal, 0),
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: TextField(
                        onChanged: (v) => ref.read(_searchQueryProvider.notifier).state = v,
                        style: AppTypography.bodyLarge.copyWith(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Search songs, artists...',
                          hintStyle: AppTypography.bodyLarge.copyWith(color: AppColors.textTertiary),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textTertiary, size: 22),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textTertiary),
                                  onPressed: () => ref.read(_searchQueryProvider.notifier).state = '',
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Filter Chips ──
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.sm, AppSpacing.pageHorizontal, 0),
                      children: [
                        _FilterChip(
                          label: 'All',
                          selected: activeFilter == 'All',
                          onTap: () { HapticHelper.selection(); ref.read(_activeFilterProvider.notifier).state = 'All'; },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _FilterChip(
                          icon: Icons.favorite_rounded,
                          label: 'Favorites',
                          selected: activeFilter == 'Favorites',
                          onTap: () { HapticHelper.selection(); ref.read(_activeFilterProvider.notifier).state = 'Favorites'; },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _FilterChip(
                          icon: Icons.schedule_rounded,
                          label: 'Recently Added',
                          selected: activeFilter == 'Recent',
                          onTap: () { HapticHelper.selection(); ref.read(_activeFilterProvider.notifier).state = 'Recent'; },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _FilterChip(
                          icon: Icons.download_rounded,
                          label: '+ Import',
                          onTap: () { HapticHelper.light(); _importFile(context, ref); },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _FilterChip(
                          icon: Icons.folder_open_rounded,
                          label: 'Batch',
                          onTap: () { HapticHelper.light(); _batchImport(context, ref); },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _FilterChip(
                          icon: Icons.language_rounded,
                          label: 'SongSelect',
                          onTap: () { HapticHelper.light(); CcliImporter.showImportDialog(context, ref); },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _FilterChip(
                          icon: Icons.file_download_outlined,
                          label: '.worship',
                          onTap: () { HapticHelper.light(); _importWorshipFile(context, ref); },
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Song list / Empty state ──
                songsAsync.when(
                  loading: () => const SliverToBoxAdapter(child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: ShimmerList(itemCount: 5),
                  )),
                  error: (e, _) => SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: Text('Error: $e', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
                      ),
                    ),
                  ),
                  data: (songs) {
                    if (songs.isEmpty) {
                      return SliverToBoxAdapter(child: _EmptySongs(
                        onAddSong: () {
                          HapticHelper.light();
                          Navigator.push(context, AppPageRoute(page: const TextSongEditorView()))
                              .then((_) => ref.invalidate(_songsProvider));
                        },
                        onImportFile: () { HapticHelper.light(); _importFile(context, ref); },
                        onImportWorship: () { HapticHelper.light(); _importWorshipFile(context, ref); },
                        onImportSongSelect: () { HapticHelper.light(); CcliImporter.showImportDialog(context, ref); },
                        onBatchImport: () { HapticHelper.light(); _batchImport(context, ref); },
                      ));
                    }

                    // Filter songs
                    var filtered = songs;
                    if (activeFilter == 'Favorites') {
                      filtered = songs.where((s) => s.usageCount > 0).toList();
                    } else if (activeFilter == 'Recent') {
                      filtered = List.of(songs)..sort((a, b) => (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)));
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.sm, AppSpacing.pageHorizontal, 0),
                      sliver: SliverList.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 1),
                        itemBuilder: (context, index) {
                          final song = filtered[index];
                          return SongListTile(
                            song: song,
                            onTap: () {
                              Navigator.push(context, AppPageRoute(page: SongDetailView(songId: song.id)))
                                  .then((_) => ref.invalidate(_songsProvider));
                            },
                            onDelete: () => ref.read(songsDaoProvider).deleteSong(song.id),
                          );
                        },
                      ),
                    );
                  },
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
      // ── FAB ──
      floatingActionButton: TapSpring(
        scaleDown: 0.92,
        onTap: () {
          HapticHelper.light();
          Navigator.push(context, AppPageRoute(page: const TextSongEditorView()))
              .then((_) => ref.invalidate(_songsProvider));
        },
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            gradient: AppColors.gradientAccent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, color: Color(0xFF1A1200), size: 22),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Add Song',
                style: AppTypography.labelLarge.copyWith(
                  color: const Color(0xFF1A1200),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Filter Chip ──
class _FilterChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    this.icon,
    required this.label,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TapSpring(
      scaleDown: 0.94,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentMuted : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: selected ? AppColors.accent.withValues(alpha: 0.3) : AppColors.outline,
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: selected ? AppColors.accent : AppColors.textTertiary),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: selected ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty Songs State ──
class _EmptySongs extends StatelessWidget {
  final VoidCallback onAddSong;
  final VoidCallback onImportFile;
  final VoidCallback onImportWorship;
  final VoidCallback onImportSongSelect;
  final VoidCallback onBatchImport;

  const _EmptySongs({
    required this.onAddSong,
    required this.onImportFile,
    required this.onImportWorship,
    required this.onImportSongSelect,
    required this.onBatchImport,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.xxl, AppSpacing.pageHorizontal, 0),
      child: Column(
        children: [
          // Illustration
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.outline, width: 0.5),
            ),
            child: const Icon(Icons.music_note_rounded, size: 36, color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Your library is empty',
            style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Import songs or create your first\nworship song to begin.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          TapSpring(
            onTap: onAddSong,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.gradientAccent,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, size: 18, color: Color(0xFF1A1200)),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Add Song',
                    style: AppTypography.labelLarge.copyWith(
                      color: const Color(0xFF1A1200),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          // Import options
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              _ImportChip(icon: Icons.folder_open_rounded, label: 'File', onTap: onImportFile),
              _ImportChip(icon: Icons.file_download_outlined, label: '.worship', onTap: onImportWorship),
              _ImportChip(icon: Icons.language_rounded, label: 'SongSelect', onTap: onImportSongSelect),
              _ImportChip(icon: Icons.queue_music_rounded, label: 'Batch', onTap: onBatchImport),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImportChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ImportChip({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TapSpring(
      scaleDown: 0.94,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: AppColors.outline, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: 6),
            Text(label, style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

final _songsProvider = FutureProvider.autoDispose<List<Song>>((ref) {
  ref.watch(songSaveVersionProvider);
  final dao = ref.watch(songsDaoProvider);
  return dao.getAllSongs();
});
