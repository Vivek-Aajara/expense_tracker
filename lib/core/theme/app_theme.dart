import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Deep Obsidian Dark Palette (Matching Django Ledgerly dashboard.css)
  static const darkBg = Color(0xFF0B0F17);
  static const darkSurface = Color(0xFF111827);
  static const darkCard = Color(0xFF111827);
  static const darkCardBorder = Color(0xFF1E293B);

  // Crisp Frosted Light Palette
  static const lightBg = Color(0xFFF1F5F9);
  static const lightSurface = Colors.white;
  static const lightCard = Colors.white;
  static const lightCardBorder = Color(0xFFE2E8F0);

  // Neo-Fintech Emerald Accents (Brand Primary)
  static const emerald = Color(0xFF10B981);
  static const emeraldDark = Color(0xFF059669);
  static const emeraldGlow = Color(0xFF34D399);

  // Category & Status Accents (Matching Django & React dashboard tokens)
  static const cyan = Color(0xFF06B6D4);
  static const rose = Color(0xFFF43F5E);
  static const amber = Color(0xFFF59E0B);
  static const indigo = Color(0xFF6366F1);
  static const purple = Color(0xFFA855F7);
  static const violet = Color(0xFF8B5CF6);

  static const slateText = Color(0xFF0F172A);
  static const mutedText = Color(0xFF94A3B8);
}

class AppTheme {
  static ThemeData get darkTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(ThemeData.dark().textTheme);
    final headingText = GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.emerald,
        secondary: AppColors.cyan,
        tertiary: AppColors.amber,
        error: AppColors.rose,
        surface: AppColors.darkCard,
        onSurface: Colors.white,
        onSurfaceVariant: AppColors.mutedText,
      ),
      textTheme: baseText.copyWith(
        displayLarge: headingText.displayLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
        displayMedium: headingText.displayMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        headlineLarge: headingText.headlineLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        headlineMedium: headingText.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        titleLarge: headingText.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        titleMedium: headingText.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        titleSmall: headingText.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkCardBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E293B).withOpacity(0.6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkCardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkCardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.emerald, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(ThemeData.light().textTheme);
    final headingText = GoogleFonts.outfitTextTheme(ThemeData.light().textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.emerald,
        secondary: AppColors.cyan,
        tertiary: AppColors.amber,
        error: AppColors.rose,
        surface: AppColors.lightCard,
        onSurface: AppColors.slateText,
        onSurfaceVariant: Color(0xFF64748B),
      ),
      textTheme: baseText.copyWith(
        displayLarge: headingText.displayLarge?.copyWith(color: AppColors.slateText, fontWeight: FontWeight.w800),
        displayMedium: headingText.displayMedium?.copyWith(color: AppColors.slateText, fontWeight: FontWeight.bold),
        headlineLarge: headingText.headlineLarge?.copyWith(color: AppColors.slateText, fontWeight: FontWeight.bold),
        headlineMedium: headingText.headlineMedium?.copyWith(color: AppColors.slateText, fontWeight: FontWeight.bold),
        titleLarge: headingText.titleLarge?.copyWith(color: AppColors.slateText, fontWeight: FontWeight.bold),
        titleMedium: headingText.titleMedium?.copyWith(color: AppColors.slateText, fontWeight: FontWeight.w600),
        titleSmall: headingText.titleSmall?.copyWith(color: AppColors.slateText, fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.slateText),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightCardBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightCardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightCardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.emerald, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
