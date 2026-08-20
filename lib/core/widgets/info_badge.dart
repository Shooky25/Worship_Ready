import 'package:flutter/material.dart';
import '../theme/tokens/app_radius.dart';
import '../theme/tokens/app_typography.dart';

class InfoBadge extends StatelessWidget {
  final String label;
  final Color color;

  const InfoBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(label, style: AppTypography.labelMedium.copyWith(color: color)),
    );
  }
}
