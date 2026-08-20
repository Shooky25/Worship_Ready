import 'package:flutter/material.dart';

/// Elevation & shadow tokens — subtle depth through surface shifts.
/// Premium apps don't use heavy drop shadows.
class AppElevation {
  AppElevation._();

  static const double none = 0;
  static const double xs = 1;
  static const double sm = 2;
  static const double md = 4;
  static const double lg = 8;
  static const double xl = 12;

  /// Barely-visible shadow for cards on surface
  static List<BoxShadow> get shadowSm => [
    BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 1)),
  ];

  /// Elevated cards
  static List<BoxShadow> get shadowMd => [
    BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 2)),
  ];

  /// Modals
  static List<BoxShadow> get shadowLg => [
    BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 4)),
  ];

  /// Primary accent glow — used very sparingly
  static List<BoxShadow> primaryGlow({double blur = 12}) => [
    BoxShadow(
      color: const Color(0xFFF5B400).withValues(alpha: 0.15),
      blurRadius: blur,
      spreadRadius: -2,
    ),
  ];
}
