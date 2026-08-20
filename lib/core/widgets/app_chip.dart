import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/tokens/app_spacing.dart';
import '../theme/tokens/app_radius.dart';

enum AppChipVariant { outlined, filled }

/// Minimal chip — outlined or filled, monochromatic with accent on selection.
class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool dense;
  final AppChipVariant variant;

  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.dense = false,
    this.variant = AppChipVariant.outlined,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFilled = variant == AppChipVariant.filled;

    return Material(
      color: selected
          ? AppColors.accent
          : isFilled
              ? AppColors.accentMuted
              : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.xs),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: dense ? AppSpacing.md : AppSpacing.lg,
            vertical: dense ? AppSpacing.xs : AppSpacing.sm,
          ),
          constraints: const BoxConstraints(minHeight: AppSpacing.touchTargetCompact),
          decoration: !isFilled
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(
                    color: selected ? AppColors.accent : AppColors.outline,
                    width: selected ? 1 : 0.5,
                  ),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected
                      ? const Color(0xFF1A1200)
                      : isFilled
                          ? AppColors.accent
                          : AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: selected
                      ? const Color(0xFF1A1200)
                      : isFilled
                          ? AppColors.accent
                          : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
