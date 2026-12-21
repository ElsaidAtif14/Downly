import '../../../core/storage/preferences/app_preferences.dart';
import '../../../core/storage/preferences/preference_keys.dart';
import 'onboarding_store.dart';

/// SharedPreferences-backed onboarding completion storage.
class SharedPreferencesOnboardingStore implements OnboardingStore {
  const SharedPreferencesOnboardingStore(this._preferences);

  final AppPreferences _preferences;

  static const completionKey = PreferenceKeys.onboardingCompleted;

  @override
  Future<bool> isCompleted() async =>
      _preferences.getBool(completionKey) ?? false;

  @override
  Future<bool> markCompleted() => _preferences.setBool(completionKey, true);
}
