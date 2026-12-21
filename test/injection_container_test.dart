import 'package:downly/core/di/injection_container.dart';
import 'package:downly/core/storage/preferences/app_preferences.dart';
import 'package:downly/core/storage/preferences/preference_keys.dart';
import 'package:downly/core/storage/secure/secure_storage_service.dart';
import 'package:downly/features/onboarding/data/onboarding_store.dart';
import 'package:downly/features/settings/data/theme_mode_store.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await getIt.reset();
  });

  test('registers storage services and feature stores as singletons', () async {
    await initDependencies();

    expect(getIt.isRegistered<AppPreferences>(), isTrue);
    expect(getIt.isRegistered<SecureStorageService>(), isTrue);
    expect(getIt.isRegistered<OnboardingStore>(), isTrue);
    expect(getIt.isRegistered<ThemeModeStore>(), isTrue);

    expect(getIt<AppPreferences>(), same(getIt<AppPreferences>()));
    expect(getIt<SecureStorageService>(), same(getIt<SecureStorageService>()));
    expect(getIt<OnboardingStore>(), same(getIt<OnboardingStore>()));
    expect(getIt<ThemeModeStore>(), same(getIt<ThemeModeStore>()));
  });

  test('initialization is idempotent and preserves registrations', () async {
    await initDependencies();
    final preferences = getIt<AppPreferences>();
    final secureStorage = getIt<SecureStorageService>();
    final onboardingStore = getIt<OnboardingStore>();
    final themeModeStore = getIt<ThemeModeStore>();

    await initDependencies();

    expect(getIt<AppPreferences>(), same(preferences));
    expect(getIt<SecureStorageService>(), same(secureStorage));
    expect(getIt<OnboardingStore>(), same(onboardingStore));
    expect(getIt<ThemeModeStore>(), same(themeModeStore));
  });

  test(
    'onboarding store uses the existing completion preference key',
    () async {
      await initDependencies();

      expect(await getIt<OnboardingStore>().isCompleted(), isFalse);
      expect(await getIt<OnboardingStore>().markCompleted(), isTrue);

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool(PreferenceKeys.onboardingCompleted), isTrue);
      expect(PreferenceKeys.onboardingCompleted, 'downly.onboarding.completed');
    },
  );

  test('theme store restores and writes through DI', () async {
    SharedPreferences.setMockInitialValues({PreferenceKeys.themeMode: 'light'});
    await initDependencies();

    expect(getIt<ThemeModeStore>().themeMode, ThemeMode.light);
    expect(
      await getIt<ThemeModeStore>().setThemeMode(ThemeMode.system),
      isTrue,
    );
    expect(getIt<ThemeModeStore>().themeMode, ThemeMode.system);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(PreferenceKeys.themeMode), 'system');
  });

  test(
    'initialization registers secure storage without platform I/O',
    () async {
      // No secure-storage mock is installed here, so any platform read or
      // write during startup would fail with a missing plugin error.
      await initDependencies();
      expect(getIt<SecureStorageService>(), isA<SecureStorageService>());
    },
  );
}
