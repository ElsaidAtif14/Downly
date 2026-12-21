import 'package:material_ui/material_ui.dart' show ThemeMode;

/// Local persistence contract for the selected application theme mode.
abstract interface class ThemeModeStore {
  /// Reads the persisted theme mode, defaulting to [ThemeMode.dark].
  ThemeMode get themeMode;

  /// Persists [mode] and returns whether the write succeeded.
  Future<bool> setThemeMode(ThemeMode mode);
}
