import 'package:expense_tracker/core/theme/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for Paisio — crisp dual-mode fintech palette.
class AppColors {
  static const ink = Color(0xFF0F172A);

  static const teal = Color(0xFF0D9488);

  static const income = Color(0xFF10B981);
  static const expense = Color(0xFFE11D48);
  static const expenseLight = Color(0xFFF43F5E);
  static const amber = Color(0xFFF59E0B);
  static const cyan = Color(0xFF0EA5E9);
  static const indigo = Color(0xFF4F46E5);
  static const gold = Color(0xFFEAB308);
  static const mutedText = Color(0xFF64748B);

  // Semantic helpers
  static const emerald = income;
  static const rose = expense;
}

/// A single set of seeds is shared by Settings, the preview and MaterialApp.
class AppTheme {
  static const presets = {
    'cyan': Color(0xFF0284C7),
    'indigo': Color(0xFF4F46E5),
    'emerald': Color(0xFF059669),
    'amber': Color(0xFFD97706),
    'rose': Color(0xFFE11D48),
    'violet': Color(0xFF7C3AED),
    'teal': Color(0xFF0D9488),
    'lime': Color(0xFF65A30D),
    'pink': Color(0xFFDB2777),
    'orange': Color(0xFFEA580C),
  };

  static Color seedFor(String key, Color? custom) {
    if (key == 'custom' && custom != null) return custom;
    if (key == 'purple') return presets['violet']!;
    if (key == 'gold') return AppColors.gold;
    return presets[key] ?? presets['cyan']!;
  }

  static ColorScheme palette(Brightness brightness, Color seed) {
    final dark = brightness == Brightness.dark;
    // Keep a custom hue visible even when the chosen shade is nearly black.
    final hsl = HSLColor.fromColor(seed);
    final tint = hsl.withLightness(.48).toColor();
    Color wash(Color base, double amount) => Color.lerp(base, tint, amount)!;
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    return scheme.copyWith(
      surface: wash(
          dark ? const Color(0xff191a1c) : Colors.white, dark ? .105 : .018),
      surfaceContainerLowest: wash(
          dark ? const Color(0xff0c0d0f) : const Color(0xfffafafa),
          dark ? .078 : .072),
      surfaceContainerLow:
          wash(dark ? const Color(0xff222326) : const Color(0xfff7f7f7), .09),
      outlineVariant:
          wash(dark ? const Color(0xff393a3d) : const Color(0xffe6e6e6), .115),
    );
  }

  static ThemeData buildTheme(
    Brightness brightness, {
    bool useSystemFont = true,
    String accentKey = 'cyan',
    Color? customColor,
  }) {
    final scheme = palette(brightness, seedFor(accentKey, customColor));
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = useSystemFont
        ? base.textTheme
        : GoogleFonts.manropeTextTheme(base.textTheme);
    final radius = BorderRadius.circular(14);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    final shape = RoundedRectangleBorder(borderRadius: radius);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      canvasColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      dividerTheme:
          DividerThemeData(color: scheme.outlineVariant, thickness: 1),
      textTheme: text.copyWith(
        titleLarge: text.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.65),
        titleMedium: text.titleMedium
            ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -.25),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          letterSpacing: -.7,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(48, 48),
          shape: shape,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(48, 48),
          shape: shape,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        enabledBorder: border,
        border: border,
        focusedBorder: border.copyWith(
            borderSide: BorderSide(color: scheme.primary, width: 1.6)),
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 1,
        shape: shape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }

  static ThemeData get lightTheme => buildTheme(Brightness.light);
  static ThemeData get darkTheme => buildTheme(Brightness.dark);
}
