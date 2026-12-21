import 'package:downly/core/storage/preferences/app_preferences.dart';
import 'package:downly/core/storage/preferences/preference_keys.dart';
import 'package:downly/features/settings/data/preferences_theme_mode_store.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(SharedPreferences, PreferencesThemeModeStore)> createStore() async {
    final preferences = await SharedPreferences.getInstance();
    return (
      preferences,
      PreferencesThemeModeStore(AppPreferences(preferences)),
    );
  }

  test('defaults to dark when no theme is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final (_, store) = await createStore();
    expect(store.themeMode, ThemeMode.dark);
  });

  for (final mode in ThemeMode.values) {
    test('persists and restores ${mode.name}', () async {
      SharedPreferences.setMockInitialValues({});
      final (preferences, store) = await createStore();

      expect(await store.setThemeMode(mode), isTrue);
      expect(preferences.getString(PreferenceKeys.themeMode), mode.name);
      expect(PreferenceKeys.themeMode, 'downly.theme.mode');

      final (_, reloaded) = await createStore();
      expect(reloaded.themeMode, mode);
    });
  }

  test('restores an existing stored theme', () async {
    SharedPreferences.setMockInitialValues({
      PreferenceKeys.themeMode: 'system',
    });
    final (_, store) = await createStore();
    expect(store.themeMode, ThemeMode.system);
  });

  test('invalid stored value falls back to dark', () async {
    SharedPreferences.setMockInitialValues({
      PreferenceKeys.themeMode: 'not-a-theme',
    });
    final (_, store) = await createStore();
    expect(store.themeMode, ThemeMode.dark);
  });

  test('unrelated preferences do not change the default theme', () async {
    SharedPreferences.setMockInitialValues({
      PreferenceKeys.onboardingCompleted: true,
      'unrelated.preference': 'system',
    });
    final (_, store) = await createStore();
    expect(store.themeMode, ThemeMode.dark);
  });
}
