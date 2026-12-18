import 'dart:io';
import 'dart:ui' as ui;

import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/main.dart';
import 'package:expense_tracker/models/category_model.dart';
import 'package:expense_tracker/models/expense_model.dart';
import 'package:expense_tracker/models/summary_model.dart';
import 'package:expense_tracker/providers/auth_provider.dart';
import 'package:expense_tracker/providers/category_provider.dart';
import 'package:expense_tracker/providers/expense_provider.dart';
import 'package:expense_tracker/providers/theme_provider.dart';
import 'package:expense_tracker/widgets/paiso_bottom_nav.dart';
import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Categories extends CategoryProvider {
  @override
  Future<void> fetchCategories() async {}
  @override
  List<CategoryModel> get categories => const [
        CategoryModel(id: 1, name: 'Groceries'),
        CategoryModel(id: 2, name: 'Transport'),
        CategoryModel(id: 3, name: 'Salary'),
      ];
}

class _Expenses extends ExpenseProvider {
  @override
  Future<void> fetchData() async {}
  @override
  DateTime get selectedMonth => DateTime(2026, 11);
  @override
  List<ExpenseModel> get expenses => [
        ExpenseModel(
            id: 1,
            title: 'Sunday market',
            amount: 1240,
            categoryName: 'Groceries',
            categoryId: 1,
            date: DateTime(2026, 11, 22)),
        ExpenseModel(
            id: 2,
            title: 'Metro pass',
            amount: 950,
            categoryName: 'Transport',
            categoryId: 2,
            date: DateTime(2026, 11, 18)),
        ExpenseModel(
            id: 3,
            title: 'Weekly groceries',
            amount: 2610,
            categoryName: 'Groceries',
            categoryId: 1,
            date: DateTime(2026, 11, 14)),
        ExpenseModel(
            id: 4,
            title: 'November salary',
            amount: 32000,
            categoryName: 'Salary',
            categoryId: 3,
            date: DateTime(2026, 11, 1),
            transactionType: 'income'),
      ];
  @override
  List<ExpenseModel> get filteredExpenses => expenses;
  @override
  ExpenseSummaryModel get summary => const ExpenseSummaryModel(
        month: '2026-11',
        count: 4,
        total: 4800,
        incomeTotal: 32000,
        expenseTotal: 4800,
        balance: 27200,
        byCategory: [
          CategorySummary(category: 'Groceries', total: 3850, count: 2),
          CategorySummary(category: 'Transport', total: 950, count: 1),
          CategorySummary(
              category: 'Salary',
              transactionType: 'income',
              total: 32000,
              count: 1),
        ],
      );
}

// Enable with --dart-define=CAPTURE=true and FLUTTER_ROOT set to the SDK.
const capture = bool.fromEnvironment('CAPTURE');
final boundary = GlobalKey();

Future<void> screenshot(WidgetTester tester, String name) async {
  if (!capture) return;
  await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: name == 'desktop' ? 1 : 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    const folder =
        String.fromEnvironment('PREVIEW_DIR', defaultValue: 'docs/screenshots');
    final file = File('$folder/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (!capture) return;
    final path =
        "${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts";
    for (final name in ['Roboto', 'MaterialIcons']) {
      final loader = FontLoader(name);
      for (final font in name == 'Roboto'
          ? ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']
          : ['materialicons-regular.otf']) {
        loader.addFont(
            File('$path/$font').readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
    }
  });

  testWidgets('mobile and wide layouts use the same selected theme',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'app_theme_mode': 'light',
      'paisio_flowing_circles': false,
      'app_accent_color_key': 'teal',
      'user_monthly_budget': 12000.0,
    });
    FlutterSecureStorage.setMockInitialValues({
      'jwt_access_token': 'test',
      'auth_username': 'Vivek',
    });
    final appearance = ThemeProvider();
    await appearance.ready;
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider.value(value: appearance),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider<CategoryProvider>(create: (_) => _Categories()),
      ChangeNotifierProvider<ExpenseProvider>(create: (_) => _Expenses()),
    ], child: RepaintBoundary(key: boundary, child: const PaisoApp())));
    await tester.pumpAndSettle();
    expect(find.text('Sunday market'), findsOneWidget);
    expect(find.text('Monthly balance'), findsOneWidget);
    expect(tester.getSize(find.text('Monthly balance')).height, greaterThan(0));
    expect(find.text('Salary'), findsNothing);
    expect(tester.takeException(), isNull);
    Future<void> tab(String title) async {
      await tester.tap(find.descendant(
          of: find.byType(PaisoBottomNavBar), matching: find.text(title)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await appearance.setCircles(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tab('Activity');
    await appearance.setCircles(false);
    expect(find.text('Metro pass'), findsOneWidget);
    await tab('Settings');
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Amethyst'));
    await tester.pumpAndSettle();
    expect(appearance.accentKey, 'violet');
    await screenshot(tester, 'appearance');
    await tab('Analytics');
    expect(Theme.of(tester.element(find.byType(PaisoBottomNavBar))).brightness,
        Brightness.dark);
    await screenshot(tester, 'analytics');
    await tab('Home');
    await screenshot(tester, 'night');
    await appearance.setThemeMode(ThemeMode.light);
    await appearance.setAccentKey('emerald');
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(PaisoBottomNavBar))).brightness,
        Brightness.light);
    await screenshot(tester, 'home');
    if (capture && const bool.fromEnvironment('GALLERY')) {
      for (final mode in [ThemeMode.dark, ThemeMode.light]) {
        await appearance.setThemeMode(mode);
        for (final key in AppTheme.presets.keys) {
          await appearance.setAccentKey(key);
          await tester.pumpAndSettle();
          await screenshot(tester, '$key-${mode.name}');
        }
      }
      await appearance.setAccentKey('emerald');
      await tester.pumpAndSettle();
    }
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final action in ['Import or export CSV', 'Add transaction']) {
      await tester.tap(find.byTooltip(action));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    await tab('Activity');
    await tab('Analytics');
    await tab('Settings');
    await tab('Home');
    tester.view.physicalSize = const Size(1280, 840);
    await tester.pumpAndSettle();
    await screenshot(tester, 'desktop');
    expect(find.byType(PaisoBottomNavBar), findsNothing);
    expect(find.text('Monthly balance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
