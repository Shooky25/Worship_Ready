import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import '../../../core/database/app_database.dart';
import '../../../core/database/dao/setlists_dao.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/utils/haptic_helper.dart';
import '../widgets/setlist_song_tile.dart';

class SetlistDetailView extends ConsumerStatefulWidget {
  final int setlistId;

  const SetlistDetailView({super.key, required this.setlistId});

  @override
  ConsumerState<SetlistDetailView> createState() => _SetlistDetailViewState();
}

class _SetlistDetailViewState extends ConsumerState<SetlistDetailView> {
  SetlistWithSongs? _data;
  String _searchQuery = '';
  List<Song> _searchResults = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final dao = ref.read(setlistsDaoProvider);
    final data = await dao.getSetlistWithSongs(widget.setlistId);
    if (mounted) setState(() { _data = data; _loading = false; });
  }

  Future<void> _search(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    final songsDao = ref.read(songsDaoProvider);
    final results = await songsDao.searchSongs(query);
    if (mounted) setState(() => _searchResults = results);
  }

  Future<void> _addSong(Song song) async {
    final dao = ref.read(setlistsDaoProvider);
    final position = (_data?.entries.length ?? 0);
    await dao.addSongToSetlist(widget.setlistId, song.id, position);
    final current = _data?.setlist;
    if (current != null) {
      await dao.updateSetlist(current.copyWith(songCount: position + 1));
    }
    setState(() {
      _searchQuery = '';
      _searchResults = [];
    });
    _load();
  }

  Future<void> _removeSong(SetlistEntry entry) async {
    final dao = ref.read(setlistsDaoProvider);
    await dao.removeSongFromSetlist(widget.setlistId, entry.song.id);
    final newCount = (_data?.entries.length ?? 1) - 1;
    final current = _data?.setlist;
    if (current != null) {
      await dao.updateSetlist(current.copyWith(songCount: newCount.clamp(0, 999999)));
    }
    _load();
  }

  Future<void> _reorder(int oldIndex, int newIndex) async {
    if (_data == null) return;
    final entries = List<SetlistEntry>.from(_data!.entries);
    final item = entries.removeAt(oldIndex);
    final insertIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;
    entries.insert(insertIndex, item);
    final songIds = entries.map((e) => e.song.id).toList();
    await ref.read(setlistsDaoProvider).reorderSetlistItems(widget.setlistId, songIds);
    _load();
  }

  Future<void> _updateTranspose(SetlistEntry entry, int transpose) async {
    final db = ref.read(databaseProvider);
    await (db.update(db.setlistItems)
      ..where((i) => i.id.equals(entry.item.id))
    ).write(SetlistItemsCompanion(transpose: Value(transpose)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2)),
      );
    }

    final setlist = _data?.setlist;
    if (setlist == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background, surfaceTintColor: Colors.transparent),
        body: const Center(child: Text('Setlist not found')),
      );
    }

    final entries = _data?.entries ?? [];
    final existingIds = entries.map((e) => e.song.id).toSet();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(setlist.name, style: AppTypography.titleLarge.copyWith(color: AppColors.textPrimary)),
        actions: [
          // Responsive play button
          GestureDetector(
            onTap: () {
              HapticHelper.light();
              ref.read(activeStageSetlistIdProvider.notifier).state = widget.setlistId;
              ref.read(currentTabIndexProvider.notifier).state = 2;
              Navigator.pop(context);
            },
            child: Container(
              margin: const EdgeInsets.only(right: AppSpacing.md),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.gradientAccent,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, size: 16, color: Color(0xFF1A1200)),
                  const SizedBox(width: 4),
                  Text('Play', style: AppTypography.labelMedium.copyWith(color: const Color(0xFF1A1200), fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.md, AppSpacing.pageHorizontal, AppSpacing.sm),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.glassBorder, width: 0.5),
              ),
              child: TextField(
                onChanged: _search,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search songs to add...',
                  hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textTertiary, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 16, color: AppColors.textTertiary),
                          onPressed: () => _search(''),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
                ),
              ),
            ),
          ),
          // Search results
          if (_searchResults.isNotEmpty)
            SizedBox(
              height: 200,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                children: _searchResults
                    .where((s) => !existingIds.contains(s.id))
                    .map((song) => ListTile(
                          leading: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppRadius.xs),
                            ),
                            child: const Icon(Icons.add_rounded, color: AppColors.accent, size: 18),
                          ),
                          title: Text(song.title, style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
                          subtitle: Text(song.artist ?? '', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
                          onTap: () {
                            HapticHelper.light();
                            _addSong(song);
                          },
                        ))
                    .toList(),
              ),
            ),
          // Song list or empty state
          if (entries.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.glassBorder, width: 0.5),
                      ),
                      child: Icon(Icons.queue_music_rounded, size: 28, color: AppColors.textTertiary.withValues(alpha: 0.5)),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('No songs yet', style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text('Search and add songs above', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ReorderableListView.builder(
                itemCount: entries.length,
                onReorder: _reorder,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return SetlistSongTile(
                    key: ValueKey('${entry.song.id}-${entry.item.id}'),
                    song: entry.song,
                    position: index + 1,
                    transpose: entry.item.transpose,
                    onTransposeChanged: (t) => _updateTranspose(entry, t),
                    onRemove: () {
                      HapticHelper.light();
                      _removeSong(entry);
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
