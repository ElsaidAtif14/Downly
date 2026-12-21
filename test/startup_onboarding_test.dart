import 'dart:async';

import 'package:downly/app/app.dart';
import 'package:downly/core/storage/preferences/app_preferences.dart';
import 'package:downly/core/storage/preferences/preference_keys.dart';
import 'package:downly/features/dashboard/dashboard_screen.dart';
import 'package:downly/features/dashboard/mobile_home_screen.dart';
import 'package:downly/features/onboarding/data/onboarding_store.dart';
import 'package:downly/features/onboarding/data/shared_preferences_onboarding_store.dart';
import 'package:downly/features/onboarding/onboarding_flow_screen.dart';
import 'package:downly/features/onboarding/widgets/welcome_scene.dart';
import 'package:downly/features/splash/splash_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

class _HangingReadStore implements OnboardingStore {
  final read = Completer<bool>();

  @override
  Future<bool> isCompleted() => read.future;

  @override
  Future<bool> markCompleted() async => true;
}

class _ThrowingReadStore implements OnboardingStore {
  int readCount = 0;

  @override
  Future<bool> isCompleted() async {
    readCount++;
    throw StateError('storage unavailable');
  }

  @override
  Future<bool> markCompleted() async => true;
}

class _ControlledWriteStore implements OnboardingStore {
  final write = Completer<bool>();
  bool completed = false;
  int writeCount = 0;

  @override
  Future<bool> isCompleted() async => completed;

  @override
  Future<bool> markCompleted() {
    writeCount++;
    return write.future.then((value) {
      if (value) completed = true;
      return value;
    });
  }
}

class _RetryableWriteStore implements OnboardingStore {
  bool completed = false;
  bool succeed = false;
  int writeCount = 0;

  @override
  Future<bool> isCompleted() async => completed;

  @override
  Future<bool> markCompleted() async {
    writeCount++;
    if (succeed) completed = true;
    return succeed;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void usePlatform(TargetPlatform platform) {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<SharedPreferencesOnboardingStore> preferencesStore() async {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesOnboardingStore(AppPreferences(preferences));
  }

  DownlyApp startupApp({
    Key? key,
    required OnboardingStore store,
    Duration splashDuration = Duration.zero,
    Duration storageTimeout = const Duration(seconds: 1),
  }) {
    return DownlyApp(
      key: key,
      onboardingStore: store,
      themeModeStore: MemoryThemeModeStore(),
      splashDuration: splashDuration,
      storageTimeout: storageTimeout,
    );
  }

  testWidgets('Android first launch shows Splash and then Welcome', (
    tester,
  ) async {
    usePlatform(TargetPlatform.android);
    setViewport(tester, const Size(390, 884));
    final store = MemoryOnboardingStore();

    await tester.pumpWidget(
      startupApp(
        store: store,
        splashDuration: const Duration(milliseconds: 900),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Downly'), findsOneWidget);
    expect(find.text('Your Media, Your Way.'), findsOneWidget);
    expect(find.byType(WelcomeScene), findsNothing);
    expect(store.readCount, 1);

    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(WelcomeScene), findsNothing);

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Everything you love. One place.'), findsOneWidget);
    expect(store.completed, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('subsequent launch shows Splash then Home without onboarding', (
    tester,
  ) async {
    usePlatform(TargetPlatform.android);
    setViewport(tester, const Size(390, 884));
    final store = MemoryOnboardingStore(completed: true);

    await tester.pumpWidget(
      startupApp(
        store: store,
        splashDuration: const Duration(milliseconds: 900),
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(OnboardingFlowScreen), findsNothing);
    expect(find.byType(WelcomeScene), findsNothing);
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(store.readCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Get Started walks all four steps, persists, and opens Home', (
    tester,
  ) async {
    usePlatform(TargetPlatform.android);
    setViewport(tester, const Size(390, 884));
    final store = MemoryOnboardingStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Everything you love. One place.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text("Let's Begin"));
    await tester.pumpAndSettle();
    expect(find.text('One link away.'), findsOneWidget);
    expect(find.textContaining('Bring your media closer.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Make it yours.'), findsOneWidget);
    expect(find.textContaining('Every detail, your choice.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Everything under control.'), findsOneWidget);
    expect(find.textContaining('Your downloads. Your way.'), findsOneWidget);
    expect(find.text('4 of 4'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(store.writeCount, 0);
    expect(store.completed, isFalse);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.byType(OnboardingFlowScreen), findsNothing);
    expect(store.completed, isTrue);
    expect(store.writeCount, 1);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.byType(OnboardingFlowScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skip on every step completes onboarding and opens Home', (
    tester,
  ) async {
    usePlatform(TargetPlatform.android);
    setViewport(tester, const Size(390, 884));
    const primaryActions = ["Let's Begin", 'Continue', 'Continue'];

    for (var step = 0; step < 4; step++) {
      final store = MemoryOnboardingStore();
      await tester.pumpWidget(
        startupApp(key: ValueKey('skip-step-$step'), store: store),
      );
      await tester.pumpAndSettle();

      for (var index = 0; index < step; index++) {
        await tester.tap(find.text(primaryActions[index]));
        await tester.pumpAndSettle();
      }

      expect(find.text('Skip'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(store.completed, isTrue);
      expect(store.writeCount, 1);

      await tester.pumpWidget(
        startupApp(key: ValueKey('skip-relaunch-$step'), store: store),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(store.readCount, 2);
      expect(store.writeCount, 1);
    }
  });

  testWidgets(
    'interrupted onboarding is not complete and restarts at Welcome',
    (tester) async {
      usePlatform(TargetPlatform.android);
      setViewport(tester, const Size(390, 884));
      final store = MemoryOnboardingStore();

      await tester.pumpWidget(startupApp(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Let's Begin"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Make it yours.'), findsOneWidget);
      expect(store.completed, isFalse);
      expect(store.writeCount, 0);

      // Simulate the process being terminated midway through onboarding.
      await tester.pumpWidget(const SizedBox.shrink());
      expect(store.completed, isFalse);

      await tester.pumpWidget(
        startupApp(key: const ValueKey('relaunch'), store: store),
      );
      await tester.pumpAndSettle();

      expect(find.text('Everything you love. One place.'), findsOneWidget);
      expect(find.byType(MobileHomeScreen), findsNothing);
      expect(store.completed, isFalse);
      expect(store.writeCount, 0);
      expect(store.readCount, 2);
    },
  );

  testWidgets(
    'Splash storage read times out into onboarding instead of hanging',
    (tester) async {
      usePlatform(TargetPlatform.android);
      setViewport(tester, const Size(390, 884));
      final store = _HangingReadStore();

      await tester.pumpWidget(
        startupApp(
          store: store,
          splashDuration: const Duration(milliseconds: 100),
          storageTimeout: const Duration(milliseconds: 300),
        ),
      );
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(OnboardingFlowScreen), findsNothing);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('Everything you love. One place.'), findsOneWidget);

      store.read.complete(false);
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('storage read failure safely shows onboarding', (tester) async {
    usePlatform(TargetPlatform.android);
    setViewport(tester, const Size(390, 884));
    final store = _ThrowingReadStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();

    expect(store.readCount, 1);
    expect(find.text('Everything you love. One place.'), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);
  });

  testWidgets('Get Started waits for completion to be saved before Home', (
    tester,
  ) async {
    usePlatform(TargetPlatform.android);
    setViewport(tester, const Size(390, 884));
    final store = _ControlledWriteStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Let's Begin"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get Started'));
    await tester.pump();

    expect(store.writeCount, 1);
    expect(find.byType(OnboardingFlowScreen), findsOneWidget);
    expect(find.text('Everything under control.'), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);

    store.write.complete(true);
    await tester.pumpAndSettle();

    expect(store.completed, isTrue);
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.byType(OnboardingFlowScreen), findsNothing);
  });

  testWidgets('failed completion stays in onboarding and can be retried', (
    tester,
  ) async {
    usePlatform(TargetPlatform.android);
    setViewport(tester, const Size(390, 884));
    final store = _RetryableWriteStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(store.writeCount, 1);
    expect(store.completed, isFalse);
    expect(find.byType(OnboardingFlowScreen), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);
    expect(
      find.text("Couldn't save onboarding progress. Please try again."),
      findsOneWidget,
    );

    store.succeed = true;
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(store.writeCount, 2);
    expect(store.completed, isTrue);
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Linux desktop first launch shows Splash, onboarding, and Desktop Dashboard',
    (tester) async {
      usePlatform(TargetPlatform.linux);
      setViewport(tester, const Size(1280, 1024));
      final store = await preferencesStore();

      await tester.pumpWidget(
        startupApp(
          store: store,
          splashDuration: const Duration(milliseconds: 900),
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(find.byType(MobileHomeScreen), findsNothing);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('Everything you love. One place.'), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);

      await tester.tap(find.text("Let's Begin"));
      await tester.pumpAndSettle();
      expect(find.text('One link away.'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Make it yours.'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Everything under control.'), findsOneWidget);

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool(PreferenceKeys.onboardingCompleted), isNull);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(MobileHomeScreen), findsNothing);
      expect(preferences.getBool(PreferenceKeys.onboardingCompleted), isTrue);
      expect(
        preferences.getBool(SharedPreferencesOnboardingStore.completionKey),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Linux desktop Skip persists completion and opens Desktop Dashboard',
    (tester) async {
      usePlatform(TargetPlatform.linux);
      setViewport(tester, const Size(1280, 1024));
      final store = await preferencesStore();

      await tester.pumpWidget(startupApp(store: store));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingFlowScreen), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(MobileHomeScreen), findsNothing);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool(PreferenceKeys.onboardingCompleted), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Linux desktop subsequent launch shows Splash then Dashboard without onboarding',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        PreferenceKeys.onboardingCompleted: true,
      });
      usePlatform(TargetPlatform.linux);
      setViewport(tester, const Size(1280, 1024));
      final store = await preferencesStore();

      await tester.pumpWidget(
        startupApp(
          store: store,
          splashDuration: const Duration(milliseconds: 900),
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsNothing);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(WelcomeScene), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(MobileHomeScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Android tablet keeps the desktop shell and skips startup gate', (
    tester,
  ) async {
    usePlatform(TargetPlatform.android);
    setViewport(tester, const Size(800, 1280));
    final store = MemoryOnboardingStore();

    await tester.pumpWidget(
      startupApp(
        store: store,
        splashDuration: const Duration(milliseconds: 900),
      ),
    );
    await tester.pump();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(OnboardingFlowScreen), findsNothing);
    expect(store.readCount, 0);
  });

  testWidgets(
    'Linux narrow first launch shows Splash, onboarding, and Mobile Home',
    (tester) async {
      usePlatform(TargetPlatform.linux);
      setViewport(tester, const Size(390, 884));
      final store = await preferencesStore();

      await tester.pumpWidget(
        startupApp(
          store: store,
          splashDuration: const Duration(milliseconds: 900),
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(MobileHomeScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsNothing);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(OnboardingFlowScreen), findsOneWidget);
      expect(find.text('Everything you love. One place.'), findsOneWidget);
      expect(find.byType(MobileHomeScreen), findsNothing);

      await tester.tap(find.text("Let's Begin"));
      await tester.pumpAndSettle();
      expect(find.text('One link away.'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Make it yours.'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Everything under control.'), findsOneWidget);

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool(PreferenceKeys.onboardingCompleted), isNull);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(preferences.getBool(PreferenceKeys.onboardingCompleted), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Linux narrow Skip persists completion and opens Mobile Home', (
    tester,
  ) async {
    usePlatform(TargetPlatform.linux);
    setViewport(tester, const Size(390, 884));
    final store = await preferencesStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingFlowScreen), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingFlowScreen), findsNothing);
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(PreferenceKeys.onboardingCompleted), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Linux narrow subsequent launch shows Splash then Mobile Home without onboarding',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        PreferenceKeys.onboardingCompleted: true,
      });
      usePlatform(TargetPlatform.linux);
      setViewport(tester, const Size(390, 884));
      final store = await preferencesStore();

      await tester.pumpWidget(
        startupApp(
          store: store,
          splashDuration: const Duration(milliseconds: 900),
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(MobileHomeScreen), findsNothing);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(WelcomeScene), findsNothing);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
