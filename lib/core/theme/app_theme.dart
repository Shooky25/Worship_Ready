import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tokens/app_typography.dart';
import 'tokens/app_spacing.dart';
import 'tokens/app_radius.dart';
import 'tokens/app_elevation.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // ── Backward-compatible shims ──
  static const Color accentGold = AppColors.accent;
  static const Color accentPurple = Color(0xFF9B7AE8);
  static const Color accentTeal = Color(0xFF4ECDC4);
  static const Color deepNavy = AppColors.background;
  static const Color textPrimary = AppColors.textPrimary;
  static const Color textSecondary = AppColors.textSecondary;
  static const Color textTertiary = AppColors.textTertiary;
  static const Color textMuted = AppColors.textTertiary;
  static const Color darkSurface = AppColors.surface;
  static const Color darkSurfaceLight = AppColors.surfaceHigh;
  static const Color darkInput = AppColors.surfaceHigh;
  static const Color borderSubtle = AppColors.outline;
  static const Color error = AppColors.error;
  static const Color success = AppColors.success;

  static const double radiusXs = AppRadius.xs;
  static const double radiusSm = AppRadius.sm;
  static const double radiusMd = AppRadius.md;
  static const double radiusLg = AppRadius.lg;
  static const double radiusFull = AppRadius.full;

  static TextStyle get displayMedium => AppTypography.displayMedium;
  static TextStyle get displaySmall => AppTypography.displaySmall;
  static TextStyle get headlineMedium => AppTypography.headlineMedium;
  static TextStyle get titleLarge => AppTypography.titleLarge;
  static TextStyle get titleMedium => AppTypography.titleMedium;
  static TextStyle get bodySmall => AppTypography.bodySmall;
  static TextStyle get bodyMedium => AppTypography.bodyMedium;
  static TextStyle get bodyLarge => AppTypography.bodyLarge;
  static TextStyle get labelMedium => AppTypography.labelMedium;
  static TextStyle get labelLarge => AppTypography.labelLarge;

  static const LinearGradient gradientGold = AppColors.gradientAccent;
  static const LinearGradient gradientPurple = LinearGradient(
    colors: [Color(0xFF2E1065), Color(0xFF1E1B4B)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient gradientPrimary = AppColors.gradientAccent;

  static BoxDecoration get glassCard => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    border: Border.all(color: AppColors.glassBorder, width: 0.5),
  );
  static const Color darkCard = AppColors.surface;

  static List<BoxShadow> glowPurple({double blur = 12}) => [
    BoxShadow(color: const Color(0xFF9B7AE8).withValues(alpha: 0.15), blurRadius: blur, spreadRadius: -2),
  ];
  static List<Color> songGradient(String? key) => AppColors.songKeyGradient(key);

  static ThemeData get dark => _buildTheme(
    ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
      primary: AppColors.accent,
      onPrimary: const Color(0xFF1A1200),
      primaryContainer: AppColors.accentMuted,
      onPrimaryContainer: AppColors.accent,
      secondary: const Color(0xFF9B7AE8),
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFF2A1F4A),
      onSecondaryContainer: const Color(0xFFD4C0FF),
      tertiary: const Color(0xFF4ECDC4),
      tertiaryContainer: const Color(0xFF0D3330),
      error: AppColors.error,
      errorContainer: AppColors.errorMuted,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineSubtle,
      shadow: const Color(0xFF000000),
      scrim: AppColors.scrim,
      surfaceContainerLowest: AppColors.surfaceLowest,
      surfaceContainerLow: AppColors.surfaceLow,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: AppColors.surfaceHighest,
    ),
  );

  static ThemeData get light => dark;

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final textTheme = GoogleFonts.interTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: GoogleFonts.inter().fontFamily,
      scaffoldBackgroundColor: AppColors.background,

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.titleLarge.copyWith(color: AppColors.textPrimary),
        iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 22),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        indicatorColor: AppColors.accent.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.inter(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.accent : AppColors.textTertiary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? AppColors.accent : AppColors.textTertiary,
          );
        }),
      ),

      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: AppSpacing.cardMargin,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.glassBorder, width: 0.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: const Color(0xFF1A1200),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
          minimumSize: const Size(0, AppSpacing.touchTarget),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: AppTypography.labelLarge.copyWith(color: const Color(0xFF1A1200), fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accentMuted,
          foregroundColor: AppColors.accent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
          minimumSize: const Size(0, AppSpacing.touchTarget),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: AppTypography.labelLarge.copyWith(color: AppColors.accent),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.glassBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
          minimumSize: const Size(0, AppSpacing.touchTarget),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: AppTypography.labelLarge.copyWith(color: AppColors.textPrimary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          minimumSize: const Size(0, AppSpacing.touchTarget),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xs)),
          textStyle: AppTypography.labelLarge.copyWith(color: AppColors.accent),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          padding: EdgeInsets.zero,
          minimumSize: const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xs)),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: GoogleFonts.inter(color: AppColors.textTertiary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.glassBorder, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.glassBorder, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.accent, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        labelStyle: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.accentMuted,
        disabledColor: AppColors.surfaceHighest,
        labelStyle: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: const BorderSide(color: AppColors.glassBorder, width: 0.5),
        ),
        showCheckmark: false,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceHigh,
        elevation: AppElevation.xl,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: AppColors.glassBorder, width: 0.5),
        ),
        titleTextStyle: AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary),
        contentTextStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHighest,
        contentTextStyle: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        elevation: AppElevation.lg,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surfaceHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
          side: const BorderSide(color: AppColors.glassBorder, width: 0.5),
        ),
        showDragHandle: true,
        dragHandleColor: AppColors.outline,
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 0.5,
        space: 0.5,
      ),

      listTileTheme: ListTileThemeData(
        contentPadding: AppSpacing.listTilePadding,
        titleTextStyle: AppTypography.bodyLarge.copyWith(color: AppColors.textPrimary),
        subtitleTextStyle: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xs)),
        minVerticalPadding: AppSpacing.sm,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return const Color(0xFF1A1200);
          return AppColors.surfaceHighest;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.accent;
          return AppColors.surfaceHighest;
        }),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.accent;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(const Color(0xFF1A1200)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xs)),
        side: const BorderSide(color: AppColors.glassBorder, width: 1.5),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.accent,
        inactiveTrackColor: AppColors.surfaceHighest,
        thumbColor: AppColors.accent,
        overlayColor: AppColors.accent.withValues(alpha: 0.1),
        valueIndicatorColor: AppColors.accent,
        valueIndicatorTextStyle: AppTypography.labelMedium.copyWith(color: const Color(0xFF1A1200)),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surfaceHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(color: AppColors.glassBorder, width: 0.5),
        ),
        elevation: AppElevation.lg,
        textStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceHighest,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.glassBorder, width: 0.5),
        ),
        textStyle: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 11),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
        linearTrackColor: AppColors.surfaceHighest,
      ),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.accent,
        selectionColor: AppColors.accent.withValues(alpha: 0.25),
        selectionHandleColor: AppColors.accent,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: const Color(0xFF1A1200),
        elevation: AppElevation.md,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
    );
  }
}
