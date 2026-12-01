import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  static const String _themeKey = 'app_theme_mode';

  ThemeMode _themeMode = ThemeMode.system;

  bool _isLoading = false;
  bool _disposed = false;

  String? _errorMessage;

  ThemeMode get themeMode => _themeMode;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String get themeLabel {
    return switch (_themeMode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };
  }

  Future<void> loadSettings() async {
    if (_isLoading || _disposed) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final preferences = await SharedPreferences.getInstance();

      final savedTheme = preferences.getString(_themeKey);

      _themeMode = switch (savedTheme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      _errorMessage = 'Unable to load settings.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> setThemeMode(ThemeMode mode) async {
    if (_isLoading || _disposed) return false;

    if (_themeMode == mode) return true;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final preferences = await SharedPreferences.getInstance();

      final saved = await preferences.setString(_themeKey, mode.name);

      if (!saved) {
        _errorMessage = 'Unable to save theme.';
        return false;
      }

      _themeMode = mode;

      return true;
    } catch (_) {
      _errorMessage = 'Unable to update theme.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void clearError() {
    if (_disposed) return;

    _errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
