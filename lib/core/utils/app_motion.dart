import 'package:flutter/material.dart';

/// Consistent easing curves for the entire app.
/// Only animate state changes, not every widget appearance.
class AppMotion {
  AppMotion._();

  // ── Easing curves ──
  /// Primary curve for most transitions — smooth deceleration
  static const Curve standard = Curves.easeOutCubic;

  /// Reverse of standard — for exits
  static const Curve standardReverse = Curves.easeInCubic;

  /// For emphasis — slightly overshoots then settles
  static const Curve emphasized = Curves.easeOutBack;

  /// For entering elements that appear from offscreen
  static const Curve enter = Curves.easeOutQuart;

  /// For exiting elements that leave the screen
  static const Curve exit = Curves.easeInQuart;

  /// For micro-interactions like button presses
  static const Curve micro = Curves.easeInOut;

  // ── Reusable tweens ──
  static final Tween<double> fadeIn = Tween<double>(begin: 0, end: 1);
  static final Tween<double> fadeOut = Tween<double>(begin: 1, end: 0);
  static final Tween<Offset> slideUp = Tween<Offset>(
    begin: const Offset(0, 0.05),
    end: Offset.zero,
  );
  static final Tween<Offset> slideDown = Tween<Offset>(
    begin: const Offset(0, -0.05),
    end: Offset.zero,
  );
  static final Tween<Offset> slideFromRight = Tween<Offset>(
    begin: const Offset(0.08, 0),
    end: Offset.zero,
  );
  static final Tween<double> scaleIn = Tween<double>(begin: 0.95, end: 1);

  // ── Stagger helper ──
  /// Returns a delayed interval for staggered list animations.
  /// [index] is the item index, [total] is total items.
  static Interval stagger(int index, {int total = 10}) {
    final start = (index * 0.05).clamp(0.0, 0.5);
    return Interval(start, (start + 0.5).clamp(start, 1.0), curve: standard);
  }
}
