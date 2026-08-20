import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../sync/providers/sync_provider.dart';
import '../../live/providers/live_session_provider.dart';
import '../providers/services_providers.dart';


class ServiceDetailView extends ConsumerWidget {
  final int serviceId;

  const ServiceDetailView({super.key, required this.serviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceAsync = ref.watch(serviceFlowDetailProvider(serviceId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(serviceAsync.valueOrNull?.name ?? 'Service'),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_circle_fill_rounded, color: AppColors.accent),
            tooltip: 'Start live',
            onPressed: serviceAsync.valueOrNull != null
                ? () => _startLive(context, ref, serviceAsync.valueOrNull!)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            tooltip: 'Delete service',
            onPressed: () => _showDeleteConfirm(context, ref, serviceId),
          ),
        ],
      ),
      body: serviceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.bodyMedium.copyWith(color: AppColors.error))),
        data: (service) {
          if (service == null) return const Center(child: Text('Service not found'));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(service),
              const Divider(height: 1, color: AppColors.divider),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: 12),
                child: Row(
                  children: [
                    Text('ORDER', style: AppTypography.labelMedium.copyWith(color: AppColors.textTertiary, letterSpacing: 0.8)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _showSongPicker(context, ref, serviceId),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add song', style: TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ref.watch(serviceFlowItemsWithSongsProvider(serviceId)).when(
                  loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent)),
                  error: (e, _) => Center(child: Text('$e', style: AppTypography.bodySmall.copyWith(color: AppColors.error))),
                  data: (items) {
                    if (items.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.library_music_outlined, size: 48, color: AppColors.textDisabled),
                            const SizedBox(height: 12),
                            Text('No items yet', style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            Text('Tap "Add song" to build your service order', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
                          ],
                        ),
                      );
                    }
                    return ReorderableListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                      itemCount: items.length,
                      onReorder: (oldIndex, newIndex) {
                        final item = items[oldIndex].item;
                        reorderServiceItem(ref, serviceId, item.id, newIndex);
                      },
                      itemBuilder: (context, index) {
                        final entry = items[index];
                        return _ServiceItemTile(
                          key: ValueKey(entry.item.id),
                          item: entry.item,
                          song: entry.song,
                          index: index,
                          onRemove: () => removeItemFromService(ref, serviceId, entry.item.id),
                          onPlay: entry.item.songId != null
                              ? () => _playSong(context, ref, entry.item)
                              : null,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(ServiceFlow service) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(service.date, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          if (service.notes != null && service.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(service.notes!, style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
          ],
        ],
      ),
    );
  }

  void _startLive(BuildContext context, WidgetRef ref, ServiceFlow service) {
    final db = ref.read(databaseProvider);
    final itemsAsync = ref.read(serviceFlowItemsProvider(serviceId));
    itemsAsync.whenData((items) async {
      final songs = <Song>[];
      for (final item in items) {
        if (item.songId == null) continue;
        final song = await (db.select(db.songs)..where((s) => s.id.equals(item.songId!))).getSingleOrNull();
        if (song != null) songs.add(song);
      }
      if (!context.mounted) return;
      if (songs.isNotEmpty) {
        ref.read(syncProvider.notifier).loadSongPlaylist(songs);
      }
      ref.read(liveSessionProvider.notifier).createSession(serviceId: serviceId);
      context.go('/live');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Started live session for "${service.name}" with ${songs.length} songs'), duration: const Duration(seconds: 2)),
      );
    });
  }

  void _showSongPicker(BuildContext context, WidgetRef ref, int serviceId) {
    final songsAsync = ref.read(allSongsProvider);
    songsAsync.whenData((songs) {
      if (!context.mounted) return;
      showModalBottomSheet(
        context: context,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
        builder: (ctx) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text('Add Song', style: AppTypography.titleMedium),
              ),
              const Divider(height: 1, color: AppColors.divider),
              Expanded(
                child: ListView.builder(
                  itemCount: songs.length,
                  itemBuilder: (context, index) {
                    final song = songs[index];
                    return ListTile(
                      leading: const Icon(Icons.music_note, color: AppColors.accent),
                      title: Text(song.title, style: AppTypography.bodyMedium),
                      subtitle: song.artist != null && song.artist!.isNotEmpty
                          ? Text(song.artist!, style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary))
                          : null,
                      onTap: () {
                        Navigator.pop(ctx);
                        addSongToService(ref, serviceId, song.id, song.title);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _playSong(BuildContext context, WidgetRef ref, ServiceFlowItem item) {
    if (item.songId == null) return;
    final db = ref.read(databaseProvider);
    (db.select(db.songs)..where((s) => s.id.equals(item.songId!))).getSingle().then((song) {
      if (context.mounted) {
        ref.read(syncProvider.notifier).playSingleSong(song);
        context.go('/live');
      }
    });
  }

  void _showDeleteConfirm(BuildContext context, WidgetRef ref, int serviceId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete service?'),
        content: const Text('This will remove the service and all its items.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              deleteService(ref, serviceId);
              if (context.mounted) context.go('/services');
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _ServiceItemTile extends StatelessWidget {
  final ServiceFlowItem item;
  final Song? song;
  final int index;
  final VoidCallback onRemove;
  final VoidCallback? onPlay;

  const _ServiceItemTile({
    super.key,
    required this.item,
    required this.index,
    required this.onRemove,
    this.onPlay,
    this.song,
  });

  @override
  Widget build(BuildContext context) {
    final isSong = item.type == 'song' && song != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: ListTile(
        leading: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          child: Center(
            child: Text('${index + 1}', style: AppTypography.labelSmall.copyWith(color: AppColors.accent, fontWeight: FontWeight.w700)),
          ),
        ),
        title: Text(item.title, style: AppTypography.bodyMedium),
        subtitle: isSong
            ? Text(
                '${song!.musicalKey ?? ''}${song!.musicalKey != null ? ' • ' : ''}${song!.defaultBpm} BPM',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
              )
            : (item.notes != null && item.notes!.isNotEmpty
                ? Text(item.notes!, style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary))
                : null),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onPlay != null)
              IconButton(
                icon: const Icon(Icons.play_arrow, size: 20, color: AppColors.accent),
                onPressed: onPlay,
              ),
            IconButton(
              icon: const Icon(Icons.close, size: 18, color: AppColors.textTertiary),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
