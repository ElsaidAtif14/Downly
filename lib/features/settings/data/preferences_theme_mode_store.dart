import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../core/storage/preferences/app_preferences.dart';
import '../../../core/storage/preferences/preference_keys.dart';
import 'theme_mode_store.dart';

/// SharedPreferences-backed theme mode storage.
class PreferencesThemeModeStore implements ThemeModeStore {
  const PreferencesThemeModeStore(this._preferences);

  final AppPreferences _preferences;

  @override
  ThemeMode get themeMode {
    final stored = _preferences.getString(PreferenceKeys.themeMode);
    for (final mode in ThemeMode.values) {
      if (mode.name == stored) return mode;
    }
    return ThemeMode.dark;
  }

  @override
  Future<bool> setThemeMode(ThemeMode mode) =>
      _preferences.setString(PreferenceKeys.themeMode, mode.name);
}
