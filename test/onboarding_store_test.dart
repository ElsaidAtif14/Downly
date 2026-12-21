import 'package:downly/core/storage/preferences/app_preferences.dart';
import 'package:downly/core/storage/preferences/preference_keys.dart';
import 'package:downly/features/onboarding/data/shared_preferences_onboarding_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferencesOnboardingStore> createStore() async {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesOnboardingStore(AppPreferences(preferences));
  }

  test('fresh install is not completed', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await createStore();
    expect(await store.isCompleted(), isFalse);
  });

  test('completion persists under the dedicated local key', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await createStore();

    expect(await store.markCompleted(), isTrue);
    expect(await store.isCompleted(), isTrue);

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getBool(SharedPreferencesOnboardingStore.completionKey),
      isTrue,
    );
    expect(
      SharedPreferencesOnboardingStore.completionKey,
      PreferenceKeys.onboardingCompleted,
    );
  });

  test(
    'existing unrelated preferences do not mark onboarding complete',
    () async {
      SharedPreferences.setMockInitialValues({'unrelated.preference': true});
      final store = await createStore();
      expect(await store.isCompleted(), isFalse);
    },
  );
}
