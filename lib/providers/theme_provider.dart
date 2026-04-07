import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Provider for theme/dark mode state
class ThemeProvider extends ChangeNotifier {
  static const String _boxName = 'settings';
  static const String _key = 'is_dark_mode';
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final box = await Hive.openBox(_boxName);
      _isDarkMode = box.get(_key, defaultValue: false) as bool;
      notifyListeners();
    } catch (_) {
      _isDarkMode = false;
    }
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    try {
      final box = await Hive.openBox(_boxName);
      await box.put(_key, _isDarkMode);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    try {
      final box = await Hive.openBox(_boxName);
      await box.put(_key, _isDarkMode);
    } catch (_) {}
    notifyListeners();
  }
}
