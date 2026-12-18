import 'package:expense_tracker/core/theme/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for Paiso — crisp dual-mode fintech palette.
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

/// Keep the original preference keys so upgrades retain the user's colour family.
class AppTheme {
  static const collection = {
    'emerald': (
      name: 'Emerald & Gold',
      base: Color(0xff184439),
      trim: Color(0xffefd494),
      paper: Color(0xfff4f4e9)
    ),
    'cyan': (
      name: 'Royal Blue',
      base: Color(0xff1d44b8),
      trim: Color(0xffb6d1ff),
      paper: Color(0xffeff3fc)
    ),
    'rose': (
      name: 'Plum Wine',
      base: Color(0xff48252f),
      trim: Color(0xffe7d4bb),
      paper: Color(0xfff8f1ed)
    ),
    'indigo': (
      name: 'Navy & Ivory',
      base: Color(0xff031e3c),
      trim: Color(0xfff2e5ca),
      paper: Color(0xfff6f4ee)
    ),
    'violet': (
      name: 'Amethyst',
      base: Color(0xff4b3266),
      trim: Color(0xffe3c6ec),
      paper: Color(0xfff6f1fa)
    ),
    'amber': (
      name: 'Sandalwood',
      base: Color(0xff574532),
      trim: Color(0xffe7c498),
      paper: Color(0xfff6efe3)
    ),
    'teal': (
      name: 'Silver Teal',
      base: Color(0xff164954),
      trim: Color(0xffb8dadd),
      paper: Color(0xffecf4f4)
    ),
    'lime': (
      name: 'Green Velvet',
      base: Color(0xff29281e),
      trim: Color(0xffc7cf9e),
      paper: Color(0xfff2f2e6)
    ),
    'pink': (
      name: 'Rose Quartz',
      base: Color(0xff793d53),
      trim: Color(0xfff0c3bb),
      paper: Color(0xfffbf1f3)
    ),
    'orange': (
      name: 'Terracotta',
      base: Color(0xff8a4024),
      trim: Color(0xfff7d7b4),
      paper: Color(0xfffcf1e7)
    ),
  };

  static final presets = Map<String, Color>.unmodifiable(
      collection.map((k, v) => MapEntry(k, v.base)));

  static Color seedFor(String key, Color? custom) {
    if (key == 'custom' && custom != null) return custom;
    return presets[key] ?? presets['emerald']!;
  }

  static ColorScheme palette(Brightness brightness, Color seed) {
    final dark = brightness == Brightness.dark;
    final pair = collection.values.where((p) => p.base == seed).firstOrNull;
    final scheme = ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity);
    final tint = HSLColor.fromColor(seed).withLightness(.44).toColor();
    Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
    final paper = pair?.paper ?? mix(Colors.white, tint, .065);
    final base =
        pair?.base ?? HSLColor.fromColor(seed).withLightness(.19).toColor();
    final trim = pair?.trim ?? mix(Colors.white, tint, .26);
    final primary =
        dark ? mix(Colors.white, tint, .39) : pair?.base ?? scheme.primary;
    final surface = dark
        ? mix(const Color(0xff1c1c1e), tint, .115)
        : mix(Colors.white, paper, .32);
    final page = dark ? mix(const Color(0xff0b0c10), tint, .082) : paper;
    return scheme.copyWith(
      primary: primary,
      onPrimary: dark ? const Color(0xff101416) : Colors.white,
      primaryContainer: base,
      onPrimaryContainer: Colors.white,
      secondaryContainer: mix(surface, primary, dark ? .15 : .10),
      onSecondaryContainer: primary,
      tertiaryContainer: trim,
      onTertiaryContainer: const Color(0xff201d19),
      surface: surface,
      surfaceContainerLowest: page,
      surfaceContainerLow: mix(surface, primary, dark ? .085 : .065),
      outlineVariant: mix(surface, primary, dark ? .145 : .12),
    );
  }

  static ThemeData buildTheme(
    Brightness brightness, {
    bool useSystemFont = true,
    String accentKey = 'emerald',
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
        headlineSmall: text.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.8),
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
