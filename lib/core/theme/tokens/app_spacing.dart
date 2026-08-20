import 'package:flutter/material.dart';

/// Spacing tokens.
/// Scale: 4, 8, 12, 16, 20, 24, 32, 40, 48
class AppSpacing {
  AppSpacing._();

  // ── Core grid ──
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  // ── Semantic ──
  static const double pageHorizontal = 16;
  static const double sectionGap = 32;
  static const double cardPadding = 16;
  static const double listItemSpacing = 1;

  // ── Touch targets ──
  static const double touchTarget = 48;
  static const double touchTargetCompact = 40;

  // ── Common paddings ──
  static final EdgeInsets cardMargin = EdgeInsets.symmetric(horizontal: md, vertical: sm);
  static final EdgeInsets listTilePadding = EdgeInsets.symmetric(horizontal: pageHorizontal, vertical: 10);
}
