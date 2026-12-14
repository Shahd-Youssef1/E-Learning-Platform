import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData? _cachedDarkTheme;

  static ThemeData get darkTheme => _cachedDarkTheme ??= _buildDarkTheme();

  static ThemeData _buildDarkTheme() {
    final darkText = ThemeData.dark().textTheme;
    final baseTextTheme = TextTheme(
      displayLarge: GoogleFonts.cairo(textStyle: darkText.displayLarge),
      displayMedium: GoogleFonts.cairo(textStyle: darkText.displayMedium),
      displaySmall: GoogleFonts.cairo(textStyle: darkText.displaySmall),
      headlineLarge: GoogleFonts.cairo(textStyle: darkText.headlineLarge),
      headlineMedium: GoogleFonts.cairo(textStyle: darkText.headlineMedium),
      headlineSmall: GoogleFonts.cairo(textStyle: darkText.headlineSmall),
      titleLarge: GoogleFonts.cairo(textStyle: darkText.titleLarge),
      titleMedium: GoogleFonts.cairo(textStyle: darkText.titleMedium),
      titleSmall: GoogleFonts.cairo(textStyle: darkText.titleSmall),
      bodyLarge: GoogleFonts.cairo(textStyle: darkText.bodyLarge),
      bodyMedium: GoogleFonts.cairo(textStyle: darkText.bodyMedium),
      bodySmall: GoogleFonts.cairo(textStyle: darkText.bodySmall),
      labelLarge: GoogleFonts.cairo(textStyle: darkText.labelLarge),
      labelMedium: GoogleFonts.cairo(textStyle: darkText.labelMedium),
      labelSmall: GoogleFonts.cairo(textStyle: darkText.labelSmall),
    ).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      primaryColor: AppColors.primary,
      fontFamily: GoogleFonts.cairo().fontFamily,
      textTheme: baseTextTheme,

      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.danger,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface.withValues(alpha: 0.75),
        selectedItemColor: AppColors.textPrimary,
        unselectedItemColor: AppColors.textSecondary,
        elevation: 0,
      ),

      cardTheme: CardThemeData(
        color: AppColors.surface.withValues(alpha: 0.8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface.withValues(alpha: 0.8),
        hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryLight),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
