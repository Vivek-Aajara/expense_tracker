import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens shared with the React Paisio dashboard.
class AppColors {
  static const lightBg = Color(0xFFEEF2FF);
  static const darkBg = Color(0xFF070915);
  static const ink = Color(0xFF0F172A);
  static const lightCard = Color(0xFFFFFFFF);
  static const darkCard = Color(0xFF161B34);
  static const primary = Color(0xFF4F46E5);
  static const primaryLight = Color(0xFF818CF8);
  static const pink = Color(0xFFEC4899);
  static const income = Color(0xFF059669);
  static const expense = Color(0xFFE11D48);
  static const amber = Color(0xFFD97706);
  static const cyan = Color(0xFF0284C7);
  static const indigo = primary;
  static const purple = Color(0xFF8B5CF6);
  static const violet = primaryLight;
  static const slateText = ink;
  static const mutedText = Color(0xFF64748B);

  // Compatibility aliases used by the existing feature screens.
  static const emerald = primary;
  static const emeraldDark = Color(0xFF4338CA);
  static const emeraldGlow = primaryLight;
  static const rose = expense;
}

class AppTheme {
  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: dark ? AppColors.primaryLight : AppColors.primary,
      brightness: brightness,
      surface: dark ? AppColors.darkCard : AppColors.lightCard,
      error: dark ? const Color(0xFFFB7185) : AppColors.expense,
    );
    final text = GoogleFonts.manropeTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme.copyWith(
        primary: dark ? AppColors.primaryLight : AppColors.primary,
        secondary: dark ? AppColors.primaryLight : AppColors.primary,
        tertiary: AppColors.pink,
        onSurfaceVariant: dark ? const Color(0xFF9AA7C7) : AppColors.mutedText,
      ),
      scaffoldBackgroundColor: dark ? AppColors.darkBg : AppColors.lightBg,
      textTheme: text
          .apply(
            bodyColor: dark ? const Color(0xFFF1F5F9) : AppColors.ink,
            displayColor: dark ? const Color(0xFFF1F5F9) : AppColors.ink,
          )
          .copyWith(
            titleLarge: text.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
            titleMedium: text.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.2),
            titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: dark ? Colors.white : AppColors.ink),
      ),
      cardTheme: CardThemeData(
        color: dark
            ? AppColors.darkCard.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.72),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
              color: Colors.white.withValues(alpha: dark ? 0.15 : 0.78)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.62),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
                color: Colors.white.withValues(alpha: dark ? 0.12 : 0.68))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
                color: dark ? AppColors.primaryLight : AppColors.primary,
                width: 1.5)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: dark ? AppColors.primaryLight : AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);
}
