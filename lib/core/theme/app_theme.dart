import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for Paisio — crisp dual-mode fintech palette.
class AppColors {
  static const lightBg = Color(0xFFEEF3FA);
  static const darkBg = Color(0xFF060914);
  static const ink = Color(0xFF0F172A);
  static const lightCard = Color(0xFFFFFFFF);
  static const darkCard = Color(0xFF11182C);

  // Brand accents
  static const primary = Color(0xFF0284C7);
  static const primaryLight = Color(0xFF38BDF8);
  static const teal = Color(0xFF0D9488);
  static const tealLight = Color(0xFF2DD4BF);

  static const pink = Color(0xFFEC4899);
  static const income = Color(0xFF10B981);
  static const expense = Color(0xFFE11D48);
  static const expenseLight = Color(0xFFF43F5E);
  static const amber = Color(0xFFF59E0B);
  static const cyan = Color(0xFF0EA5E9);
  static const indigo = Color(0xFF4F46E5);
  static const purple = Color(0xFF8B5CF6);
  static const violet = Color(0xFF38BDF8);
  static const orange = Color(0xFFF97316);
  static const gold = Color(0xFFEAB308);
  static const slateText = ink;
  static const mutedText = Color(0xFF64748B);

  // Semantic helpers
  static const emerald = income;
  static const emeraldDark = Color(0xFF059669);
  static const emeraldGlow = Color(0xFF34D399);
  static const rose = expense;

  static Color accent(bool isDark) => isDark ? primaryLight : primary;
  static Color ctaBg(bool isDark) =>
      isDark ? const Color(0xFF0284C7) : const Color(0xFF0F172A);
  static Color ctaFg(bool isDark) => Colors.white;
  static Color ctaBorder(bool isDark) => isDark
      ? const Color(0xFF38BDF8).withValues(alpha: 0.45)
      : Colors.white.withValues(alpha: 0.16);
}

class AppTheme {
  static Color getAccentColor(String accentKey, bool isDark, {Color? customColor}) {
    if (accentKey == 'custom' && customColor != null) {
      return customColor;
    }

    switch (accentKey) {
      case 'indigo':
        return isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);
      case 'emerald':
        return isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
      case 'amber':
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
      case 'rose':
        return isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48);
      case 'purple':
        return isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED);
      case 'pink':
        return isDark ? const Color(0xFFF472B6) : const Color(0xFFDB2777);
      case 'orange':
        return isDark ? const Color(0xFFFB923C) : const Color(0xFFEA580C);
      case 'gold':
        return isDark ? const Color(0xFFFDE047) : const Color(0xFFCA8A04);
      case 'teal':
        return isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488);
      case 'cyan':
      default:
        return isDark ? AppColors.primaryLight : AppColors.primary;
    }
  }

  static Color getSecondaryColor(String accentKey, bool isDark, {Color? customColor}) {
    if (accentKey == 'custom' && customColor != null) {
      final hsv = HSVColor.fromColor(customColor);
      final secHsv = hsv.withHue((hsv.hue + 30) % 360).withSaturation((hsv.saturation * 0.85).clamp(0.0, 1.0));
      return secHsv.toColor();
    }

    switch (accentKey) {
      case 'indigo':
        return isDark ? const Color(0xFFA5B4FC) : const Color(0xFF6366F1);
      case 'emerald':
        return isDark ? const Color(0xFF6EE7B7) : const Color(0xFF10B981);
      case 'amber':
        return isDark ? const Color(0xFFFCD34D) : const Color(0xFFF59E0B);
      case 'rose':
        return isDark ? const Color(0xFFFDA4AF) : const Color(0xFFF43F5E);
      case 'purple':
        return isDark ? const Color(0xFFC4B5FD) : const Color(0xFF8B5CF6);
      case 'pink':
        return isDark ? const Color(0xFFFBCFE8) : const Color(0xFFEC4899);
      case 'orange':
        return isDark ? const Color(0xFFFDBA74) : const Color(0xFFF97316);
      case 'gold':
        return isDark ? const Color(0xFFFEF08A) : const Color(0xFFEAB308);
      case 'teal':
        return isDark ? const Color(0xFF5EEAD4) : const Color(0xFF14B8A6);
      case 'cyan':
      default:
        return isDark ? AppColors.tealLight : AppColors.teal;
    }
  }

  static ThemeData buildTheme(
    Brightness brightness, {
    bool useSystemFont = true,
    String accentKey = 'cyan',
    Color? customColor,
  }) {
    final dark = brightness == Brightness.dark;
    final accent = getAccentColor(accentKey, dark, customColor: customColor);
    final secondary = getSecondaryColor(accentKey, dark, customColor: customColor);
    final ctaBg = accent;
    final ctaFg = Colors.white;

    final baseTextTheme = ThemeData(brightness: brightness).textTheme;
    final TextTheme text = useSystemFont
        ? baseTextTheme
        : GoogleFonts.manropeTextTheme(baseTextTheme);

    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
      surface: dark ? AppColors.darkCard : AppColors.lightCard,
      error: dark ? const Color(0xFFFB7185) : AppColors.expense,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme.copyWith(
        primary: accent,
        onPrimary: dark ? const Color(0xFF06131F) : Colors.white,
        secondary: secondary,
        onSecondary: dark ? const Color(0xFF041C1A) : Colors.white,
        tertiary: accent,
        onSurface: dark ? const Color(0xFFF1F5F9) : AppColors.ink,
        onSurfaceVariant:
            dark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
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
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: dark ? Colors.white : AppColors.ink),
        titleTextStyle: text.titleLarge?.copyWith(
          color: dark ? const Color(0xFFF8FAFC) : AppColors.ink,
          fontWeight: FontWeight.w800,
          fontSize: 20,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: dark
            ? AppColors.darkCard.withValues(alpha: 0.78)
            : Colors.white.withValues(alpha: 0.82),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
              color: Colors.white.withValues(alpha: dark ? 0.12 : 0.82)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ctaBg,
          foregroundColor: ctaFg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark ? const Color(0xFFE2E8F0) : AppColors.ink,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          side: BorderSide(
            color: dark
                ? Colors.white.withValues(alpha: 0.16)
                : Colors.black.withValues(alpha: 0.14),
          ),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark
            ? Colors.white.withValues(alpha: 0.055)
            : Colors.white.withValues(alpha: 0.72),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: TextStyle(
          color: dark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        floatingLabelStyle: TextStyle(
          color: accent,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        hintStyle: TextStyle(
          color: dark
              ? const Color(0xFF64748B)
              : const Color(0xFF94A3B8),
          fontSize: 14,
        ),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
                color: dark
                    ? Colors.white.withValues(alpha: 0.11)
                    : Colors.black.withValues(alpha: 0.08))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: accent, width: 1.6)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: AppColors.expense, width: 1.2)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: AppColors.expense, width: 1.6)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ctaBg,
        foregroundColor: ctaFg,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? const Color(0xFF0F172A) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }

  static ThemeData get lightTheme => buildTheme(Brightness.light);
  static ThemeData get darkTheme => buildTheme(Brightness.dark);
}
