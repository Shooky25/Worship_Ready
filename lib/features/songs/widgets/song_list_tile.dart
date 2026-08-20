import 'package:flutter/material.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/widgets/tap_spring.dart';
import '../views/solo_practice_view.dart';
import '../../../core/utils/app_page_route.dart';
import '../../../core/utils/haptic_helper.dart';

class SongListTile extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const SongListTile({
    super.key,
    required this.song,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final keyColors = AppColors.songKeyGradient(song.musicalKey);
    final hasKey = song.musicalKey != null && song.musicalKey!.isNotEmpty;

    return Dismissible(
      key: ValueKey(song.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: const Icon(Icons.delete_rounded, color: AppColors.textPrimary, size: 22),
      ),
      child: TapSpring(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              // Album artwork placeholder (key-colored)
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  gradient: LinearGradient(
                    colors: keyColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: hasKey
                      ? Text(
                          song.musicalKey!,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : const Icon(Icons.music_note_rounded, color: AppColors.textTertiary, size: 20),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              // Title + meta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (song.artist != null && song.artist!.isNotEmpty) song.artist!,
                        if (hasKey) 'Key ${song.musicalKey}',
                        '${song.defaultBpm} BPM',
                        song.timeSignature,
                      ].join(' • '),
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Overflow menu
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert_rounded, color: AppColors.textTertiary, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                color: AppColors.surfaceHigh,
                onSelected: (v) {
                  HapticHelper.light();
                  if (v == 'practice') {
                    Navigator.push(context, AppPageRoute(page: SoloPracticeView(songId: song.id)));
                  } else if (v == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'practice',
                    child: Row(
                      children: [
                        Icon(Icons.play_circle_outline_rounded, size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 12),
                        Text('Solo Practice', style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                        const SizedBox(width: 12),
                        Text('Delete', style: AppTypography.bodyMedium.copyWith(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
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
    return result ?? false;
  }
}
