import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class BeatIndicator extends StatelessWidget {
  final int currentBeat;
  final int beatsPerMeasure;
  final double beatProgress;

  const BeatIndicator({
    super.key,
    required this.currentBeat,
    required this.beatsPerMeasure,
    required this.beatProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(beatsPerMeasure, (i) {
        final isActive = i == currentBeat;
        final isAccent = i == 0;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            width: isActive ? 14 : 10,
            height: isActive ? 14 : 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? (isAccent ? AppTheme.accentGold : AppColors.textPrimary)
                  : AppTheme.textMuted,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: (isAccent ? AppTheme.accentGold : AppColors.textPrimary)
                            .withValues(alpha: 0.5),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}
