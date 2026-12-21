import 'package:downly/app/app.dart';
import 'package:downly/core/di/injection_container.dart';
import 'package:downly/core/storage/preferences/preference_keys.dart';
import 'package:downly/features/dashboard/mobile_home_screen.dart';
import 'package:downly/features/onboarding/onboarding_flow_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({
      PreferenceKeys.onboardingCompleted: true,
    });
  });

  tearDown(() async {
    await getIt.reset();
  });

  void setDesktopViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpApp(WidgetTester tester) async {
    await initDependencies();
    await tester.pumpWidget(
      const DownlyApp(
        splashDuration: Duration.zero,
        storageTimeout: Duration(seconds: 1),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> restartApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await getIt.reset();
    await pumpApp(tester);
  }

  Brightness currentBrightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

  Future<void> selectTheme(WidgetTester tester, String label) async {
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('first launch defaults to the dark theme', (tester) async {
    setDesktopViewport(tester);
    await pumpApp(tester);

    expect(currentBrightness(tester), Brightness.dark);
  });

  testWidgets('Light selection persists and restores after restart', (
    tester,
  ) async {
    setDesktopViewport(tester);
    await pumpApp(tester);
    await selectTheme(tester, 'Light');
    expect(currentBrightness(tester), Brightness.light);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(PreferenceKeys.themeMode), 'light');

    await restartApp(tester);
    expect(currentBrightness(tester), Brightness.light);
  });

  testWidgets('System selection persists and restores after restart', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    setDesktopViewport(tester);
    await pumpApp(tester);
    await selectTheme(tester, 'System');
    expect(
      tester
          .widget<SegmentedButton<ThemeMode>>(
            find.byType(SegmentedButton<ThemeMode>),
          )
          .selected,
      {ThemeMode.system},
    );

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(PreferenceKeys.themeMode), 'system');

    await restartApp(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SegmentedButton<ThemeMode>>(
            find.byType(SegmentedButton<ThemeMode>),
          )
          .selected,
      {ThemeMode.system},
    );
    expect(currentBrightness(tester), Brightness.light);
  });

  testWidgets('Dark selection restores after restart', (tester) async {
    SharedPreferences.setMockInitialValues({
      PreferenceKeys.themeMode: 'dark',
      PreferenceKeys.onboardingCompleted: true,
    });
    setDesktopViewport(tester);
    await pumpApp(tester);

    expect(currentBrightness(tester), Brightness.dark);
  });

  testWidgets('invalid stored theme falls back to dark', (tester) async {
    SharedPreferences.setMockInitialValues({
      PreferenceKeys.themeMode: 'sepia',
      PreferenceKeys.onboardingCompleted: true,
    });
    setDesktopViewport(tester);
    await pumpApp(tester);

    expect(currentBrightness(tester), Brightness.dark);
  });

  testWidgets(
    'onboarding completion persists through DI with startup behavior preserved',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.physicalSize = const Size(390, 884);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpApp(tester);
      expect(find.byType(OnboardingFlowScreen), findsOneWidget);
      expect(find.text('Everything you love. One place.'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileHomeScreen), findsOneWidget);

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool(PreferenceKeys.onboardingCompleted), isTrue);

      await restartApp(tester);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
    },
  );
}
