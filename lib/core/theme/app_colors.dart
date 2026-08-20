import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Surfaces — charcoal, not pure black ──
  static const Color background = Color(0xFF121214);
  static const Color surface1 = Color(0xFF1C1D21);
  static const Color surface2 = Color(0xFF232429);
  static const Color surfaceRail = Color(0xFF121214);

  // ── Text ──
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8A8D96);
  static const Color textMuted = Color(0xFF5C5E66);
  static const Color textTertiary = Color(0xFF5C5E66);
  static const Color textDisabled = Color(0xFF475569);

  // ── Accent — vibrant violet ──
  static const Color accent = Color(0xFF8B5CF6);
  static const Color accentSoft = Color(0xFFB9A6FF);
  static const Color accentOnFill = Color(0xFFFFFFFF);
  static const Color accentMuted = Color(0xFF2A2250);
  static const Color accentDark = Color(0xFF7C3AED);

  // ── Status — used ONLY for connection/presence state ──
  static const Color live = Color(0xFF22E07A);
  static const Color liveOnFill = Color(0xFF0A3D1F);

  // ── Semantic ──
  static const Color error = Color(0xFFEF4444);
  static const Color errorMuted = Color(0xFF2A0F0F);
  static const Color success = Color(0xFF10B981);
  static const Color successMuted = Color(0xFF0D2614);
  static const Color warning = Color(0xFFF59E0B);

  // ── Divider ──
  static const Color divider = Color(0xFF26272C);

  // ── Outline & borders ──
  static const Color outline = Color(0x1AFFFFFF);
  static const Color outlineSubtle = Color(0x0DFFFFFF);
  static const Color glassBorder = Color(0x14FFFFFF);
  static const Color glassFill = Color(0x0AFFFFFF);
  static const Color cardBorder = Color(0x14FFFFFF);

  // ── Scrim ──
  static const Color scrim = Color(0x99000000);

  // ── Backward-compat aliases ──
  static const Color surface = surface1;
  static const Color surfaceLow = background;
  static const Color surfaceLowest = background;
  static const Color surfaceHigh = surface2;
  static const Color surfaceHighest = surface2;
  static const Color darkBackground = background;
  static const Color darkSurface = surface1;
  static const Color darkOnSurface = textPrimary;

  // ── Avatar palette — deterministic per-user hash ──
  static const List<Color> avatarPalette = [
    Color(0xFF8B5CF6),
    Color(0xFF22E07A),
    Color(0xFFF0997B),
    Color(0xFF378ADD),
    Color(0xFFED93B1),
  ];

  // ── Section colors ──
  static Color sectionColor(String name) {
    final lower = name.toLowerCase();
    if (lower.startsWith('intro')) return const Color(0xFF5BA3D9);
    if (lower.startsWith('verse')) return const Color(0xFF5BBF7A);
    if (lower.startsWith('chorus') || lower.startsWith('ch')) return accent;
    if (lower.startsWith('bridge')) return const Color(0xFF9B7AE8);
    if (lower.startsWith('pre')) return const Color(0xFF4ECDC4);
    if (lower.startsWith('outro')) return const Color(0xFFE07A6A);
    if (lower.startsWith('tag')) return const Color(0xFFD47AA0);
    if (lower.startsWith('instrumental')) return const Color(0xFF6B7280);
    if (lower.startsWith('solo')) return const Color(0xFFE0A060);
    if (lower.startsWith('ending') || lower.startsWith('end')) return const Color(0xFFD48A50);
    return const Color(0xFF6B7280);
  }

  // ── Interactive states ──
  static Color hover(Color base) => base.withValues(alpha: 0.08);
  static Color focus(Color base) => base.withValues(alpha: 0.12);
  static Color pressed(Color base) => base.withValues(alpha: 0.16);

  // ── Song key colors ──
  static List<Color> songKeyGradient(String? key) {
    switch (key?.toUpperCase()) {
      case 'C': case 'AM': return [const Color(0xFF1A2332), const Color(0xFF0F1520)];
      case 'D': case 'BM': return [const Color(0xFF221B38), const Color(0xFF140F28)];
      case 'E': case 'DBM': return [const Color(0xFF0E1F1A), const Color(0xFF081510)];
      case 'F': case 'DM': return [const Color(0xFF2A1510), const Color(0xFF1C0D0A)];
      case 'G': case 'EM': return [const Color(0xFF261E0D), const Color(0xFF1A1408)];
      case 'A': case 'F#M': return [const Color(0xFF1A2332), const Color(0xFF121A28)];
      case 'B': case 'ABM': return [const Color(0xFF231438), const Color(0xFF180D28)];
      default: return [const Color(0xFF1C2029), const Color(0xFF111419)];
    }
  }

  // ── Gradients ──
  static const LinearGradient gradientAccent = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradientPrimary = gradientAccent;
  static const LinearGradient gradientSurface = LinearGradient(
    colors: [Color(0xFF111419), Color(0xFF0D0F14)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient gradientBackground = LinearGradient(
    colors: [Color(0xFF0C0E12), Color(0xFF08090C)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Radial glow ──
  static RadialGradient glowAmber({double opacity = 0.12}) => RadialGradient(
    colors: [accent.withValues(alpha: opacity), Colors.transparent],
  );

  static RadialGradient glowCenter({double opacity = 0.06}) => RadialGradient(
    colors: [Colors.white.withValues(alpha: opacity), Colors.transparent],
  );
}
