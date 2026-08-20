import 'package:flutter/material.dart';

extension ThemeColors on BuildContext {
  Color get background => Theme.of(this).scaffoldBackgroundColor;
  Color get surface => Theme.of(this).colorScheme.surface;
  Color get surfaceHigh => Theme.of(this).colorScheme.surfaceContainerHigh;
  Color get surfaceHighest => Theme.of(this).colorScheme.surfaceContainerHighest;
  Color get textPrimary => Theme.of(this).colorScheme.onSurface;
  Color get textSecondary => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get textTertiary => Theme.of(this).colorScheme.outline;
  Color get divider => Theme.of(this).dividerColor;
  Color get error => Theme.of(this).colorScheme.error;
  Color get accentOnFill => Theme.of(this).colorScheme.onPrimary;
  Color get textMuted => Theme.of(this).colorScheme.outline;
}
