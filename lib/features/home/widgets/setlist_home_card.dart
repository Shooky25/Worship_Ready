import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class SetlistHomeCard extends StatelessWidget {
  final Setlist setlist;
  final VoidCallback onTap;

  const SetlistHomeCard({
    super.key,
    required this.setlist,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppTheme.glassCard.copyWith(
          border: Border.all(
            color: AppColors.surface,
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppTheme.gradientGold,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentGold.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  setlist.name.isNotEmpty ? setlist.name[0].toUpperCase() : '?',
                  style: GoogleFonts.inter(
                    color: AppColors.background,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    setlist.name,
                    style: AppTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.library_music_rounded, size: 14, color: AppTheme.textTertiary),
                      const SizedBox(width: 4),
                      Text(
                        '${setlist.songCount} song${setlist.songCount == 1 ? '' : 's'}',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textTertiary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.accentGold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppTheme.radiusXs),
              ),
              child: Icon(Icons.chevron_right_rounded, color: AppTheme.accentGold, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
