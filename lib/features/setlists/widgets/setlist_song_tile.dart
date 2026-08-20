import 'package:flutter/material.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/utils/haptic_helper.dart';

class SetlistSongTile extends StatefulWidget {
  final Song song;
  final int position;
  final int transpose;
  final ValueChanged<int> onTransposeChanged;
  final VoidCallback onRemove;
  final VoidCallback? onTap;

  const SetlistSongTile({
    super.key,
    required this.song,
    required this.position,
    required this.transpose,
    required this.onTransposeChanged,
    required this.onRemove,
    this.onTap,
  });

  @override
  State<SetlistSongTile> createState() => _SetlistSongTileState();
}

class _SetlistSongTileState extends State<SetlistSongTile> {
  late int _transpose;

  @override
  void initState() {
    super.initState();
    _transpose = widget.transpose;
  }

  @override
  void didUpdateWidget(SetlistSongTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transpose != widget.transpose) {
      _transpose = widget.transpose;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('${widget.song.id}-${widget.position}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmRemove(context),
      onDismissed: (_) => widget.onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.glassBorder, width: 0.5),
          ),
        child: Row(
          children: [
            // Position number
            SizedBox(
              width: 24,
              child: Text(
                '${widget.position}',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary, fontWeight: FontWeight.bold),
              ),
            ),
            // Drag handle
            Icon(Icons.drag_handle_rounded, color: AppColors.textTertiary.withValues(alpha: 0.5), size: 18),
            const SizedBox(width: 8),
            // Song info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.song.title,
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                  if (widget.song.artist != null && widget.song.artist!.isNotEmpty)
                    Text(widget.song.artist!,
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            // Transpose controls
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _transpose > -12
                      ? () {
                          HapticHelper.light();
                          setState(() {
                            _transpose--;
                            widget.onTransposeChanged(_transpose);
                          });
                        }
                      : null,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Icon(Icons.remove,
                        size: 14,
                        color: _transpose > -12 ? AppColors.textSecondary : AppColors.textTertiary.withValues(alpha: 0.3)),
                  ),
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    _transpose == 0 ? '0' : (_transpose > 0 ? '+$_transpose' : '$_transpose'),
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: _transpose == 0 ? AppColors.textTertiary : AppColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _transpose < 12
                      ? () {
                          HapticHelper.light();
                          setState(() {
                            _transpose++;
                            widget.onTransposeChanged(_transpose);
                          });
                        }
                      : null,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Icon(Icons.add,
                        size: 14,
                        color: _transpose < 12 ? AppColors.textSecondary : AppColors.textTertiary.withValues(alpha: 0.3)),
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

  Future<bool> _confirmRemove(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Remove song', style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary)),
        content: Text('Remove "${widget.song.title}" from setlist?',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              HapticHelper.light();
              Navigator.pop(ctx, true);
            },
            child: Text('Remove', style: AppTypography.labelLarge.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
