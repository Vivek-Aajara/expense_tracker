import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/category_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await DioClient.instance.restoreConfiguredBaseUrl();
  final appearance = ThemeProvider();
  await appearance.ready;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appearance),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
      ],
      child: const PaisioApp(),
    ),
  );
}

class _SmoothScrollBehavior extends MaterialScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}

class PaisioApp extends StatelessWidget {
  const PaisioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      title: 'Paisio',
      themeAnimationDuration: themeProvider.isLowEndMode
          ? Duration.zero
          : const Duration(milliseconds: 240),
      themeAnimationCurve: Curves.easeOutCubic,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        final icons = dark ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            statusBarIconBrightness: icons,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: icons,
          ),
          child: child!,
        );
      },
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _SmoothScrollBehavior(),
      theme: AppTheme.buildTheme(
        Brightness.light,
        useSystemFont: themeProvider.useSystemFont,
        accentKey: themeProvider.accentKey,
        customColor: themeProvider.customColor,
      ),
      darkTheme: AppTheme.buildTheme(
        Brightness.dark,
        useSystemFont: themeProvider.useSystemFont,
        accentKey: themeProvider.accentKey,
        customColor: themeProvider.customColor,
      ),
      themeMode: themeProvider.themeMode,
      home: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          if (auth.restoringSession) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          if (auth.isAuthenticated) {
            return const MainShell();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}
