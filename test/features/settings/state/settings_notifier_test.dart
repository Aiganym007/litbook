import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:litbook/features/settings/state/settings_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsNotifier settings;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsNotifier();
  });

  tearDown(() {
    settings.dispose();
  });

  test('Default settings use system theme and all filter', () async {
    await settings.loadSettings();

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.defaultSearchFilter, 'all');
    expect(settings.isLoading, isFalse);
  });

  test('Saved theme is restored', () async {
    SharedPreferences.setMockInitialValues({'app_theme_mode': 'dark'});

    await settings.loadSettings();

    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.themeLabel, 'Dark');
  });

  test('Saved search filter is restored', () async {
    SharedPreferences.setMockInitialValues({'default_search_filter': 'author'});

    await settings.loadSettings();

    expect(settings.defaultSearchFilter, 'author');
    expect(settings.filterLabel, 'Author');
  });

  test('Theme survives creation of a new notifier', () async {
    expect(await settings.setThemeMode(ThemeMode.dark), isTrue);

    final restored = SettingsNotifier();
    addTearDown(restored.dispose);

    await restored.loadSettings();

    expect(restored.themeMode, ThemeMode.dark);
  });

  test('Default filter survives creation of a new notifier', () async {
    expect(await settings.setDefaultSearchFilter('title'), isTrue);

    final restored = SettingsNotifier();
    addTearDown(restored.dispose);

    await restored.loadSettings();

    expect(restored.defaultSearchFilter, 'title');
  });

  test('Invalid filter is rejected', () async {
    final saved = await settings.setDefaultSearchFilter('invalid');

    expect(saved, isFalse);
    expect(settings.defaultSearchFilter, 'all');
    expect(settings.errorMessage, isNotNull);
  });

  test('Invalid stored settings use safe defaults', () async {
    SharedPreferences.setMockInitialValues({
      'app_theme_mode': 'invalid',
      'default_search_filter': 'invalid',
    });

    await settings.loadSettings();

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.defaultSearchFilter, 'all');
  });

  test('Changing theme does not overwrite search filter', () async {
    await settings.setDefaultSearchFilter('author');
    await settings.setThemeMode(ThemeMode.dark);

    final restored = SettingsNotifier();
    addTearDown(restored.dispose);

    await restored.loadSettings();

    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.defaultSearchFilter, 'author');
  });
}
