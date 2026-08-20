import 'package:flutter/material.dart';

/// Semantic icon tokens. Consistent sizing and opacity.
class AppIcons {
  AppIcons._();

  // Sizes
  static const double sizeXs = 16;
  static const double sizeSm = 20;
  static const double sizeMd = 24;
  static const double sizeLg = 32;
  static const double sizeXl = 40;

  // Touch target wrapper ensures 48dp minimum
  static double get touchTargetSize => 48;

  /// Wraps any icon in a 48dp touch target
  static Widget touchTarget({
    required IconData icon,
    required VoidCallback? onPressed,
    double iconSize = sizeSm,
    Color? color,
    String? tooltip,
    bool semantic = true,
  }) {
    final btn = IconButton(
      icon: Icon(icon, size: iconSize, color: color),
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip, child: btn);
    }
    return btn;
  }
}
