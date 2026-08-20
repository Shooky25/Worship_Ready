import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/tokens/app_spacing.dart';
import '../theme/tokens/app_radius.dart';
import '../theme/tokens/app_typography.dart';

/// Minimal surface card — depth through layered surfaces, not decoration.
/// One primary purpose per card. No gradients, no heavy borders.
class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? color;
  final bool elevated;
  final bool dense;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.color,
    this.elevated = false,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = color ?? (elevated ? AppColors.surfaceHigh : AppColors.surface);

    return Padding(
      padding: margin ?? EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: AppSpacing.xs),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          splashColor: AppColors.textPrimary.withValues(alpha: 0.04),
          highlightColor: AppColors.textPrimary.withValues(alpha: 0.02),
          child: Padding(
            padding: padding ?? EdgeInsets.all(dense ? AppSpacing.md : AppSpacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}
