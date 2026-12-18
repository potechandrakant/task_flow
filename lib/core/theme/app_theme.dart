import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData light() {
    final colors = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: GoogleFonts.interTextTheme(),
      inputDecorationTheme: _inputTheme(
        surface: AppColors.surface,
        border: AppColors.border,
        focus: AppColors.primary,
        label: AppColors.secondaryText,
      ),
      cardTheme: _cardTheme(AppColors.surface, AppColors.border),
    );
  }

  static ThemeData dark() {
    final colors =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkText,
          onSurfaceVariant: AppColors.darkSecondaryText,
          outline: AppColors.darkBorder,
          outlineVariant: AppColors.darkBorder,
          surfaceContainerLowest: AppColors.darkBackground,
          surfaceContainerLow: AppColors.darkSurface,
          surfaceContainer: AppColors.darkSurface,
          surfaceContainerHigh: AppColors.darkSurfaceRaised,
          surfaceContainerHighest: AppColors.darkSurfaceRaised,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme,
      ).apply(bodyColor: AppColors.darkText, displayColor: AppColors.darkText),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkText,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: _inputTheme(
        surface: AppColors.darkSurfaceRaised,
        border: AppColors.darkBorder,
        focus: AppColors.secondary,
        label: AppColors.darkSecondaryText,
      ),
      cardTheme: _cardTheme(AppColors.darkSurface, AppColors.darkBorder),
      dividerTheme: const DividerThemeData(color: AppColors.darkBorder),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.3),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: colors.onSurfaceVariant),
        ),
      ),
    );
  }

  static InputDecorationTheme _inputTheme({
    required Color surface,
    required Color border,
    required Color focus,
    required Color label,
  }) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: border),
    );

    return InputDecorationTheme(
      filled: true,
      fillColor: surface,
      labelStyle: TextStyle(color: label),
      hintStyle: TextStyle(color: label),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: BorderSide(color: focus, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  static CardThemeData _cardTheme(Color surface, Color border) {
    return CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border),
      ),
    );
  }
}
