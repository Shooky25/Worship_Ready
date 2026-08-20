import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography tokens — Apple Music / Spotify hierarchy.
/// Display 34 → Headline 28 → Title 22 → Body 16 → Caption 13
class AppTypography {
  AppTypography._();

  // ── Display ── (34)
  static TextStyle displayLarge = GoogleFonts.inter(
    fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.8, height: 1.15,
  );
  static TextStyle displayMedium = GoogleFonts.inter(
    fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.2,
  );
  static TextStyle displaySmall = GoogleFonts.inter(
    fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.3, height: 1.25,
  );

  // ── Headline ── (28)
  static TextStyle headlineLarge = GoogleFonts.inter(
    fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.2,
  );
  static TextStyle headlineMedium = GoogleFonts.inter(
    fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.3, height: 1.3,
  );
  static TextStyle headlineSmall = GoogleFonts.inter(
    fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.1, height: 1.3,
  );

  // ── Title ── (22)
  static TextStyle titleLarge = GoogleFonts.inter(
    fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.3, height: 1.3,
  );
  static TextStyle titleMedium = GoogleFonts.inter(
    fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: 0.1, height: 1.35,
  );
  static TextStyle titleSmall = GoogleFonts.inter(
    fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.1, height: 1.4,
  );

  // ── Body ── (16)
  static TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.w400, height: 1.5,
  );
  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 15, fontWeight: FontWeight.w400, height: 1.45,
  );
  static TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 13, fontWeight: FontWeight.w400, height: 1.4,
  );

  // ── Label ── (13)
  static TextStyle labelLarge = GoogleFonts.inter(
    fontSize: 15, fontWeight: FontWeight.w500, letterSpacing: 0.1, height: 1.3,
  );
  static TextStyle labelMedium = GoogleFonts.inter(
    fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.2, height: 1.3,
  );
  static TextStyle labelSmall = GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.4, height: 1.3,
  );
}
