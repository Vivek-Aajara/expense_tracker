import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _themePrefKey = 'app_theme_mode';
  static const _fontPrefKey = 'app_use_system_font';
  static const _accentPrefKey = 'app_accent_color_key';
  static const _customColorPrefKey = 'app_custom_color_value';
  static const _lowEndPrefKey = 'app_low_end_mode';
  static const _highFpsPrefKey = 'app_high_fps_mode';

  ThemeMode _themeMode = ThemeMode.dark;
  bool _useSystemFont = true; // Phone default font!
  String _accentKey = 'cyan';
  int _customColorValue = 0xFF0284C7;
  bool _isLowEndMode = false;
  bool _isHighFpsEnabled = true;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get useSystemFont => _useSystemFont;
  String get accentKey => _accentKey;
  Color get customColor => Color(_customColorValue);
  bool get isLowEndMode => _isLowEndMode;
  bool get isHighFpsEnabled => _isHighFpsEnabled;

  ThemeProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeStr = prefs.getString(_themePrefKey) ?? 'dark';
    if (themeStr == 'system') {
      _themeMode = ThemeMode.system;
    } else if (themeStr == 'light') {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.dark;
    }

    _useSystemFont = prefs.getBool(_fontPrefKey) ?? true;
    _accentKey = prefs.getString(_accentPrefKey) ?? 'cyan';
    _customColorValue = prefs.getInt(_customColorPrefKey) ?? 0xFF0284C7;
    _isLowEndMode = prefs.getBool(_lowEndPrefKey) ?? false;
    _isHighFpsEnabled = prefs.getBool(_highFpsPrefKey) ?? true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    final str = mode == ThemeMode.system
        ? 'system'
        : (mode == ThemeMode.light ? 'light' : 'dark');
    await prefs.setString(_themePrefKey, str);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.dark) {
      await setThemeMode(ThemeMode.light);
    } else {
      await setThemeMode(ThemeMode.dark);
    }
  }

  Future<void> setUseSystemFont(bool value) async {
    _useSystemFont = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fontPrefKey, value);
    notifyListeners();
  }

  Future<void> setAccentKey(String key) async {
    _accentKey = key;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accentPrefKey, key);
    notifyListeners();
  }

  Future<void> setCustomColor(Color color) async {
    _customColorValue = color.value;
    _accentKey = 'custom';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_customColorPrefKey, _customColorValue);
    await prefs.setString(_accentPrefKey, 'custom');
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

  Future<void> setHighFps(value) async {
    _isHighFpsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_highFpsPrefKey, _isHighFpsEnabled);
    notifyListeners();
  }
}
