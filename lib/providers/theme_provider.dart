import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _themePrefKey = 'app_theme_mode';
  static const _lowEndPrefKey = 'app_low_end_mode';
  static const _highFpsPrefKey = 'app_high_fps_mode';

  ThemeMode _themeMode = ThemeMode.dark;
  bool _isLowEndMode = false;
  bool _isHighFpsEnabled = true;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLowEndMode => _isLowEndMode;
  bool get isHighFpsEnabled => _isHighFpsEnabled;

  ThemeProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themePrefKey) ?? true;
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    _isLowEndMode = prefs.getBool(_lowEndPrefKey) ?? false;
    _isHighFpsEnabled = prefs.getBool(_highFpsPrefKey) ?? true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themePrefKey, _themeMode == ThemeMode.dark);
    notifyListeners();
  }

  Future<void> toggleLowEndMode() async {
    _isLowEndMode = !_isLowEndMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lowEndPrefKey, _isLowEndMode);
    notifyListeners();
  }

  Future<void> setLowEndMode(bool value) async {
    _isLowEndMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lowEndPrefKey, _isLowEndMode);
    notifyListeners();
  }

  Future<void> toggleHighFps() async {
    _isHighFpsEnabled = !_isHighFpsEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_highFpsPrefKey, _isHighFpsEnabled);
    notifyListeners();
  }

  Future<void> setHighFps(bool value) async {
    _isHighFpsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_highFpsPrefKey, _isHighFpsEnabled);
    notifyListeners();
  }
}

