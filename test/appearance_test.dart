import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/providers/theme_provider.dart';
import 'package:expense_tracker/screens/settings/settings_screen.dart';
import 'package:expense_tracker/widgets/sun_moon_toggle.dart';
import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('all ten themes change the background and surface in both modes', () {
    for (final brightness in Brightness.values) {
      final themes = AppTheme.presets.keys
          .map((key) => AppTheme.buildTheme(brightness, accentKey: key))
          .toList();
      expect(
          themes.map((t) => t.scaffoldBackgroundColor).toSet(), hasLength(10));
      expect(themes.map((t) => t.colorScheme.surface).toSet(), hasLength(10));
      for (final t in themes) {
        expect(t.cardTheme.color, t.colorScheme.surface);
        expect(t.dialogTheme.backgroundColor, t.colorScheme.surface);
        expect(t.appBarTheme.backgroundColor, t.scaffoldBackgroundColor);
        expect(t.filledButtonTheme.style!.backgroundColor!.resolve({}),
            t.colorScheme.primary);
      }
    }
  });

  test('mode and custom colour survive restarting the app', () async {
    final prefs = ThemeProvider();
    await prefs.ready;
    await prefs.setThemeMode(ThemeMode.light);
    await prefs.setCustomColor(const Color(0xff772244));
    await prefs.setCircles(false);
    final restored = ThemeProvider();
    await restored.ready;
    expect(restored.circles, isFalse);
    expect(restored.themeMode, ThemeMode.light);
    expect(restored.accentKey, 'custom');
    expect(restored.customColor, const Color(0xff772244));
  });

  testWidgets(
      'system toggle follows brightness, theme applies, cancel keeps the palette',
      (tester) async {
    tester.view.physicalSize = const Size(340, 810);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final settings = ThemeProvider();
    await settings.ready;
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: settings,
      child: Consumer<ThemeProvider>(
          builder: (context, prefs, _) => MaterialApp(
                themeMode: prefs.themeMode,
                theme: AppTheme.buildTheme(Brightness.light,
                    accentKey: prefs.accentKey, customColor: prefs.customColor),
                darkTheme: AppTheme.buildTheme(Brightness.dark,
                    accentKey: prefs.accentKey, customColor: prefs.customColor),
                home: const Scaffold(
                    body: SingleChildScrollView(
                        child: Column(children: [
                  SunMoonToggle(),
                  AppearanceCard(),
                ]))),
              )),
    ));
    ThemeData current() =>
        Theme.of(tester.element(find.byType(AppearanceCard)));
    expect(current().brightness, Brightness.dark);
    await tester.tap(find.byType(SunMoonToggle));
    await tester.pumpAndSettle();
    expect(current().brightness, Brightness.light);
    final original = current().scaffoldBackgroundColor;
    await tester.tap(find.byTooltip('Amethyst'));
    await tester.pumpAndSettle();
    expect(current().scaffoldBackgroundColor, isNot(original));
    expect(settings.accentKey, 'violet');
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'FFCC00');
    await tester.pump();
    await tester.tap(find.byTooltip('Cancel'));
    await tester.pumpAndSettle();
    expect(settings.accentKey, 'violet');
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'FFCC00');
    await tester.pump();
    await tester.tap(find.text('Apply colour'));
    await tester.pumpAndSettle();
    expect(settings.customColor, const Color(0xffffcc00));
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(current().brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}
