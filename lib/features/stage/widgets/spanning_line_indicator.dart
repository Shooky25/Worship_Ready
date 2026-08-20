import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class SpanningLineIndicator extends StatelessWidget {
  final double progress;

  const SpanningLineIndicator({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Container(
        height: 4,
        width: double.infinity,
        color: Colors.grey[900],
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: progress.clamp(0.0, 1.0),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.accentGold, Color(0xFFFF6B35)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
