import 'package:downly/app/app.dart';
import 'package:downly/features/onboarding/data/onboarding_store.dart';
import 'package:downly/features/settings/data/theme_mode_store.dart';
import 'package:material_ui/material_ui.dart';

/// In-memory store used by tests that need deterministic startup timing.
class MemoryOnboardingStore implements OnboardingStore {
  MemoryOnboardingStore({this.completed = false});

  bool completed;
  int readCount = 0;
  int writeCount = 0;

  @override
  Future<bool> isCompleted() async {
    readCount++;
    return completed;
  }

  @override
  Future<bool> markCompleted() async {
    writeCount++;
    completed = true;
    return true;
  }
}

/// In-memory theme store used by tests to avoid platform storage.
class MemoryThemeModeStore implements ThemeModeStore {
  MemoryThemeModeStore({this.themeMode = ThemeMode.dark});

  @override
  ThemeMode themeMode;
  int writeCount = 0;

  @override
  Future<bool> setThemeMode(ThemeMode mode) async {
    writeCount++;
    themeMode = mode;
    return true;
  }
}

/// App with an already-completed store and an instant Splash transition.
DownlyApp buildTestApp({
  Key? key,
  bool onboardingCompleted = true,
  OnboardingStore? onboardingStore,
  ThemeModeStore? themeModeStore,
}) {
  return DownlyApp(
    key: key,
    onboardingStore:
        onboardingStore ??
        MemoryOnboardingStore(completed: onboardingCompleted),
    themeModeStore: themeModeStore ?? MemoryThemeModeStore(),
    splashDuration: Duration.zero,
    storageTimeout: const Duration(seconds: 1),
  );
}
