import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import '../../../core/database/app_database.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/pco_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/utils/haptic_helper.dart';
import '../utils/setlist_io.dart';
import '../widgets/setlist_card.dart';
import '../../../core/widgets/skeleton_loader.dart';
import 'setlist_editor_view.dart';
import 'setlist_detail_view.dart';

class SetlistsTab extends ConsumerWidget {
  const SetlistsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setlistsAsync = ref.watch(_setlistsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Setlists', style: AppTypography.displayMedium.copyWith(color: AppColors.textPrimary)),
                  const Spacer(),
                  // Responsive import button
                  _HeaderButton(
                    icon: Icons.file_upload_outlined,
                    tooltip: 'Import setlists',
                    onTap: () async {
                      HapticHelper.light();
                      final dao = ref.read(setlistsDaoProvider);
                      final count = await SetlistIO.importAll(dao);
                      if (count != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Imported $count setlist${count == 1 ? '' : 's'}')),
                        );
                      }
                      ref.invalidate(_setlistsProvider);
                    },
                  ),
                  const SizedBox(width: 8),
                  _HeaderButton(
                    icon: Icons.file_download_outlined,
                    tooltip: 'Export setlists',
                    onTap: () async {
                      HapticHelper.light();
                      final dao = ref.read(setlistsDaoProvider);
                      final path = await SetlistIO.exportAll(dao);
                      if (path != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Exported to $path')),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  _HeaderButton(
                    icon: Icons.cloud_sync_rounded,
                    tooltip: 'Sync with Planning Center',
                    onTap: () async {
                      HapticHelper.light();
                      final service = PcoService();
                      await service.loadCredentials();
                      if (!service.isConfigured) {
                        await PcoService.showConfigDialog(context, onSaved: () async {
                          if (context.mounted) _syncPco(context, ref, service);
                        });
                      } else {
                        _syncPco(context, ref, service);
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  // Create new setlist button
                  Semantics(
                    label: 'Create new setlist',
                    button: true,
                    child: GestureDetector(
                      onTap: () {
                        HapticHelper.light();
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const SetlistEditorView()))
                            .then((_) => ref.invalidate(_setlistsProvider));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradientAccent,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.add_rounded, size: 16, color: Color(0xFF1A1200)),
                            const SizedBox(width: 4),
                            Text('New', style: AppTypography.labelMedium.copyWith(color: const Color(0xFF1A1200), fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: setlistsAsync.when(
                  loading: () => const SetlistListSkeleton(),
                  error: (e, _) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Error: $e', style: AppTypography.bodyMedium.copyWith(color: AppColors.error)),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => ref.invalidate(_setlistsProvider),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              border: Border.all(color: AppColors.glassBorder, width: 0.5),
                            ),
                            child: Text('Retry', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  data: (setlists) {
                    if (setlists.isEmpty) {
                      return Center(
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
                            Text('No setlists yet', style: AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary)),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Create a setlist to organize your songs for Sunday',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            GestureDetector(
                              onTap: () {
                                HapticHelper.light();
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const SetlistEditorView()))
                                    .then((_) => ref.invalidate(_setlistsProvider));
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                decoration: BoxDecoration(
                                  gradient: AppColors.gradientAccent,
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                ),
                                child: Text('Create setlist',
                                    style: AppTypography.labelLarge.copyWith(color: const Color(0xFF1A1200), fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async => ref.invalidate(_setlistsProvider),
                      color: AppColors.accent,
                      child: ListView.separated(
                        itemCount: setlists.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final setlist = setlists[index];
                          return SetlistCard(
                            setlist: setlist,
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => SetlistDetailView(setlistId: setlist.id),
                              )).then((_) => ref.invalidate(_setlistsProvider));
                            },
                            onDelete: () {
                              HapticHelper.light();
                              ref.read(setlistsDaoProvider).deleteSetlist(setlist.id);
                              ref.invalidate(_setlistsProvider);
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.glassBorder, width: 0.5),
          ),
          child: Icon(icon, size: 18, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

final _setlistsProvider = FutureProvider.autoDispose<List<Setlist>>((ref) {
  return ref.watch(setlistsDaoProvider).getAllSetlists();
});

Future<void> _syncPco(BuildContext context, WidgetRef ref, PcoService service) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
  );

  final setlists = await service.fetchSetlists();
  if (!context.mounted) return;
  Navigator.pop(context);

  if (setlists.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No setlists found in Planning Center')),
    );
    return;
  }

  final selected = await showDialog<Set<String>>(
    context: context,
    builder: (ctx) {
      final selectedIds = <String>{};
      return StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text('Import from Planning Center',
              style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: setlists.length,
              itemBuilder: (_, i) {
                final s = setlists[i];
                final isSelected = selectedIds.contains(s['id']);
                return CheckboxListTile(
                  title: Text(s['title'] ?? '', style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
                  subtitle: Text(s['date'] ?? '', style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
                  value: isSelected,
                  activeColor: AppColors.accent,
                  checkColor: const Color(0xFF1A1200),
                  onChanged: (v) {
                    setDialogState(() {
                      if (v == true) {
                        selectedIds.add(s['id'] as String);
                      } else {
                        selectedIds.remove(s['id']);
                      }
                    });
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary)),
            ),
            TextButton(
              onPressed: selectedIds.isEmpty ? null : () => Navigator.pop(ctx, selectedIds),
              child: Text('Import', style: AppTypography.labelLarge.copyWith(color: AppColors.accent)),
            ),
          ],
        ),
      );
    },
  );

  if (selected == null || selected.isEmpty || !context.mounted) return;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
  );

  final dao = ref.read(setlistsDaoProvider);
  final songsDao = ref.read(songsDaoProvider);
  var importedCount = 0;

  for (final planId in selected) {
    final plan = setlists.firstWhere((p) => p['id'] == planId);
    final title = plan['title'] as String? ?? 'Untitled';
    final date = plan['date'] as String? ?? '';

    final setlistId = await dao.insertSetlist(
      SetlistsCompanion(name: Value(title), description: Value('From PCO — $date')),
    );

    final items = await service.fetchSetlistItems(planId);
    var pos = 0;
    for (final item in items) {
      final songTitle = item['title'] as String? ?? 'Untitled';
      final songKey = item['key'] as String? ?? '';

      final existingSongs = await songsDao.searchSongs(songTitle);
      var songId = existingSongs.isNotEmpty ? existingSongs.first.id : null;

      if (songId == null) {
        songId = await songsDao.insertSong(
          SongsCompanion(
            title: Value(songTitle),
            musicalKey: Value(songKey.isNotEmpty ? songKey : null),
          ),
        );
      }

      await dao.addSongToSetlist(setlistId, songId, pos);
      pos++;
    }

    importedCount++;
  }

  if (context.mounted) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Imported $importedCount setlist${importedCount == 1 ? '' : 's'} from Planning Center')),
    );
    ref.invalidate(_setlistsProvider);
  }
}
