import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  static const String _themeKey = 'app_theme_mode';
  static const String _filterKey = 'default_search_filter';

  static const List<String> searchFilters = ['all', 'title', 'author'];

  ThemeMode _themeMode = ThemeMode.system;
  String _defaultSearchFilter = 'all';

  bool _isLoading = false;
  bool _disposed = false;

  String? _errorMessage;

  ThemeMode get themeMode => _themeMode;
  String get defaultSearchFilter => _defaultSearchFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get themeLabel => switch (_themeMode) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System',
  };

  String get filterLabel => switch (_defaultSearchFilter) {
    'title' => 'Title',
    'author' => 'Author',
    _ => 'All',
  };

  Future<void> loadSettings() async {
    if (_isLoading || _disposed) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final preferences = await SharedPreferences.getInstance();

      _themeMode = switch (preferences.getString(_themeKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

      final savedFilter = preferences.getString(_filterKey);

      _defaultSearchFilter =
          savedFilter != null && searchFilters.contains(savedFilter)
          ? savedFilter
          : 'all';
    } catch (_) {
      _errorMessage = 'Unable to load settings.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> _savePreference(
    String key,
    String value,
    VoidCallback apply,
  ) async {
    if (_isLoading || _disposed) return false;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(key, value);

      if (!saved) {
        _errorMessage = 'Unable to save settings.';
        return false;
      }

      if (_disposed) return false;

      apply();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to update settings.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> setThemeMode(ThemeMode mode) async {
    if (_isLoading || _disposed) return false;
    if (_themeMode == mode) return true;

    return _savePreference(_themeKey, mode.name, () => _themeMode = mode);
  }

  Future<bool> setDefaultSearchFilter(String filter) async {
    if (_isLoading || _disposed) return false;

    if (!searchFilters.contains(filter)) {
      _errorMessage = 'Invalid search filter.';
      _notify();
      return false;
    }

    if (_defaultSearchFilter == filter) return true;

    return _savePreference(
      _filterKey,
      filter,
      () => _defaultSearchFilter = filter,
    );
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
