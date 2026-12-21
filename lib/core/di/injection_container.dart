import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/onboarding/data/onboarding_store.dart';
import '../../features/onboarding/data/shared_preferences_onboarding_store.dart';
import '../../features/settings/data/preferences_theme_mode_store.dart';
import '../../features/settings/data/theme_mode_store.dart';
import '../storage/preferences/app_preferences.dart';
import '../storage/secure/secure_storage_service.dart';

final getIt = GetIt.instance;

Future<void> initDependencies() async {
  if (!getIt.isRegistered<AppPreferences>()) {
    final preferences = await SharedPreferences.getInstance();
    getIt.registerSingleton<AppPreferences>(AppPreferences(preferences));
  }

  if (!getIt.isRegistered<SecureStorageService>()) {
    getIt.registerSingleton<SecureStorageService>(
      const SecureStorageService(FlutterSecureStorage()),
    );
  }

  if (!getIt.isRegistered<OnboardingStore>()) {
    getIt.registerSingleton<OnboardingStore>(
      SharedPreferencesOnboardingStore(getIt<AppPreferences>()),
    );
  }

  if (!getIt.isRegistered<ThemeModeStore>()) {
    getIt.registerSingleton<ThemeModeStore>(
      PreferencesThemeModeStore(getIt<AppPreferences>()),
    );
  }
}
