import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class VisualMetronome extends StatelessWidget {
  final int currentBeat;
  final int beatsPerMeasure;
  final double beatProgress;

  const VisualMetronome({
    super.key,
    required this.currentBeat,
    required this.beatsPerMeasure,
    required this.beatProgress,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _MetronomePainter(
          currentBeat: currentBeat,
          beatsPerMeasure: beatsPerMeasure,
          beatProgress: beatProgress,
        ),
      ),
    );
  }
}

class _MetronomePainter extends CustomPainter {
  final int currentBeat;
  final int beatsPerMeasure;
  final double beatProgress;

  _MetronomePainter({
    required this.currentBeat,
    required this.beatsPerMeasure,
    required this.beatProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final isAccent = currentBeat == 0;
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) * 0.45;

    // Ring pulse — expands with beatProgress, fades toward edge
    final ringRadius = maxRadius * (0.05 + 0.95 * beatProgress);
    final ringOpacity = (1.0 - beatProgress).clamp(0.0, 0.3);

    if (ringOpacity > 0.01) {
      final ringColor = isAccent
          ? AppTheme.accentGold
          : AppColors.textSecondary;

      _drawPulseRing(canvas, center, ringRadius, ringColor, ringOpacity, maxRadius);
      _drawGlow(canvas, center, ringRadius, ringColor, ringOpacity, size);
    }

    // Small steady center dot
    _drawCenterDot(canvas, center, isAccent, maxRadius);

    // Subtle edge flash on accent
    if (isAccent && beatProgress < 0.5) {
      _drawEdgeFlash(canvas, size);
    }
  }

  void _drawPulseRing(Canvas canvas, Offset center, double radius, Color color, double opacity, double maxRadius) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0 * (1.0 - (radius / maxRadius) * 0.6).clamp(0.5, 3.0)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final gradient = RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [
        color.withValues(alpha: opacity),
        color.withValues(alpha: opacity * 0.3),
      ],
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    paint.shader = gradient.createShader(rect);

    canvas.drawCircle(center, radius, paint);
  }

  void _drawGlow(Canvas canvas, Offset center, double radius, Color color, double opacity, Size size) {
    final glowRadius = radius * 1.4;
    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

    final glowGradient = RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [
        color.withValues(alpha: opacity * 0.15),
        color.withValues(alpha: 0),
      ],
    );

    final rect = Rect.fromCircle(center: center, radius: glowRadius);
    glowPaint.shader = glowGradient.createShader(rect);

    canvas.drawCircle(center, glowRadius, glowPaint);
  }

  void _drawCenterDot(Canvas canvas, Offset center, bool isAccent, double maxRadius) {
    final dotPaint = Paint()
      ..style = PaintingStyle.fill;

    final dotGradient = RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [
        isAccent ? AppTheme.accentGold : AppColors.textSecondary,
        isAccent
            ? AppTheme.accentGold.withValues(alpha: 0.3)
            : AppColors.textSecondary.withValues(alpha: 0.3),
      ],
    );

    final dotRadius = isAccent ? 4.0 : 2.5;
    final dotRect = Rect.fromCircle(center: center, radius: dotRadius * 3);
    dotPaint.shader = dotGradient.createShader(dotRect);

    canvas.drawCircle(center, dotRadius, dotPaint);
  }

  void _drawEdgeFlash(Canvas canvas, Size size) {
    final flashPaint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    final flashGradient = RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [
        const Color(0xFF1C1C1E).withValues(alpha: 0),
        AppTheme.accentGold.withValues(alpha: 0.06),
        AppTheme.accentGold.withValues(alpha: 0.02),
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final rect = Offset.zero & size;
    flashPaint.shader = flashGradient.createShader(rect);

    canvas.drawRect(rect, flashPaint);
  }

  @override
  bool shouldRepaint(_MetronomePainter oldDelegate) {
    return oldDelegate.currentBeat != currentBeat ||
        oldDelegate.beatsPerMeasure != beatsPerMeasure ||
        (oldDelegate.beatProgress - beatProgress).abs() > 0.001;
  }
}
