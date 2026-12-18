import 'package:expense_tracker/core/theme/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _themePrefKey = 'app_theme_mode';
  static const _fontPrefKey = 'app_use_system_font';
  static const _accentPrefKey = 'app_accent_color_key';
  static const _customColorPrefKey = 'app_custom_color_value';
  static const _lowEndPrefKey = 'app_low_end_mode';

  ThemeMode _themeMode = ThemeMode.system;
  bool _useSystemFont = true;
  String _accentKey = 'emerald';
  int _customColorValue = 0xFF0284C7;
  static const _motionKey = 'paisio_flowing_circles';
  bool _circles = true;
  bool get circles => _circles;
  Future<void> setCircles(bool enabled) async {
    _circles = enabled;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_motionKey, enabled);
  }

  bool _isLowEndMode = false;

  ThemeMode get themeMode => _themeMode;
  bool get useSystemFont => _useSystemFont;
  String get accentKey => _accentKey;
  Color get customColor => Color(_customColorValue);
  bool get isLowEndMode => _isLowEndMode;

  late final Future<void> ready;

  ThemeProvider() {
    ready = _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeStr = prefs.getString(_themePrefKey) ?? 'system';
    if (themeStr == 'system') {
      _themeMode = ThemeMode.system;
    } else if (themeStr == 'light') {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.dark;
    }

    _useSystemFont = prefs.getBool(_fontPrefKey) ?? true;
    _accentKey = prefs.getString(_accentPrefKey) ?? 'emerald';
    if (_accentKey == 'purple') _accentKey = 'violet';
    _customColorValue = prefs.getInt(_customColorPrefKey) ?? 0xFF0284C7;
    if (_accentKey == 'gold') _accentKey = 'amber';
    _circles = prefs.getBool(_motionKey) ?? true;
    _isLowEndMode = prefs.getBool(_lowEndPrefKey) ?? false;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themePrefKey, mode.name);
  }

  Future<void> toggleTheme(Brightness current) => setThemeMode(
        current == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
      );

  Future<void> setUseSystemFont(bool value) async {
    _useSystemFont = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fontPrefKey, value);
  }

  Future<void> setAccentKey(String key) async {
    _accentKey = key;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accentPrefKey, key);
  }

  Future<void> setCustomColor(Color color) async {
    _customColorValue = color.toARGB32();
    _accentKey = 'custom';
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_customColorPrefKey, _customColorValue);
    await prefs.setString(_accentPrefKey, 'custom');
  }

  Future<void> setLowEndMode(bool value) async {
    _isLowEndMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lowEndPrefKey, _isLowEndMode);
  }
}
