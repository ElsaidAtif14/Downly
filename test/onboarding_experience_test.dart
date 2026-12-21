import 'package:downly/app/app.dart';
import 'package:downly/app/app_theme.dart';
import 'package:downly/features/dashboard/dashboard_screen.dart';
import 'package:downly/features/dashboard/mobile_home_screen.dart';
import 'package:downly/features/onboarding/onboarding_flow_screen.dart';
import 'package:downly/features/onboarding/widgets/control_visual.dart';
import 'package:downly/features/onboarding/widgets/discovery_visual.dart';
import 'package:downly/features/onboarding/widgets/freedom_visual.dart';
import 'package:downly/features/onboarding/widgets/welcome_visual.dart';
import 'package:downly/features/splash/splash_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app.dart';

void main() {
  void useAndroid() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
  }

  void useLinux() {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Finder assetImage(String assetName) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == assetName,
    );
  }

  Widget themedApp({required ThemeData theme, required Widget home}) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: home,
    );
  }

  Widget onboardingForTheme(ThemeData theme, {Key? key}) {
    return themedApp(
      theme: theme,
      home: OnboardingFlowScreen(
        key: key ?? ValueKey('onboarding-${theme.brightness}'),
        onComplete: () async => true,
      ),
    );
  }

  DownlyApp startupApp({
    Key? key,
    required MemoryOnboardingStore store,
    Duration splashDuration = Duration.zero,
  }) {
    return DownlyApp(
      key: key,
      onboardingStore: store,
      themeModeStore: MemoryThemeModeStore(),
      splashDuration: splashDuration,
      storageTimeout: const Duration(seconds: 1),
    );
  }

  Future<void> advance(WidgetTester tester, String label) async {
    final button = find.text(label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('Splash renders Light and Dark artwork with approved copy', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));

    for (final entry in <(ThemeData, String)>[
      (DownlyTheme.light, 'assets/images/splash_3d_light.jpg'),
      (DownlyTheme.dark, 'assets/images/splash_3d_dark.jpg'),
    ]) {
      final (theme, artwork) = entry;
      await tester.pumpWidget(
        themedApp(theme: theme, home: const SplashScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('Downly'), findsOneWidget);
      expect(find.text('Your Media, Your Way.'), findsOneWidget);
      expect(assetImage(artwork), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(SplashScreen))).brightness,
        theme.brightness,
      );
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        theme.scaffoldBackgroundColor,
      );
      expect(find.byKey(const ValueKey('splash-entrance')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'all four onboarding steps render their copy and visuals in both themes',
    (tester) async {
      setViewport(tester, const Size(390, 884));

      for (final theme in [DownlyTheme.light, DownlyTheme.dark]) {
        final isDark = theme.brightness == Brightness.dark;
        final label = isDark ? 'dark' : 'light';
        await tester.pumpWidget(onboardingForTheme(theme));
        await tester.pumpAndSettle();

        // Welcome
        expect(find.text('Everything you love. One place.'), findsOneWidget);
        expect(
          find.textContaining('Save videos, high-fidelity audio'),
          findsOneWidget,
        );
        expect(find.text("Let's Begin"), findsOneWidget);
        expect(find.byType(WelcomeVisual), findsOneWidget);
        expect(
          assetImage(
            isDark
                ? 'assets/images/onboarding_welcome_3d_dark.jpg'
                : 'assets/images/onboarding_welcome_3d_light.jpg',
          ),
          findsOneWidget,
          reason: 'Welcome artwork ($label)',
        );
        expect(
          Theme.of(tester.element(find.byType(WelcomeVisual))).brightness,
          theme.brightness,
        );
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          theme.scaffoldBackgroundColor,
          reason: 'onboarding scaffold ($label)',
        );
        expect(tester.takeException(), isNull, reason: 'Welcome ($label)');

        // Discovery
        await advance(tester, "Let's Begin");
        expect(find.text('One link away.'), findsOneWidget);
        expect(find.textContaining('Bring your media closer.'), findsOneWidget);
        expect(find.text('Continue'), findsOneWidget);
        expect(find.byType(DiscoveryVisual), findsOneWidget);
        expect(
          find.text('https://media.stream/watch?v=impeller'),
          findsOneWidget,
        );
        expect(find.text('Flutter 3.24 Impeller Deep Dive'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Discovery ($label)');

        // Freedom
        await advance(tester, 'Continue');
        expect(find.text('Make it yours.'), findsOneWidget);
        expect(
          find.textContaining('Every detail, your choice.'),
          findsOneWidget,
        );
        expect(find.byType(FreedomVisual), findsOneWidget);
        expect(find.text('Resolution'), findsOneWidget);
        expect(find.text('1080p · 60fps'), findsOneWidget);
        expect(find.text('Container'), findsOneWidget);
        expect(find.text('Audio Track'), findsOneWidget);
        expect(find.text('Subtitles'), findsOneWidget);
        expect(find.text('English (CC)'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Freedom ($label)');

        // Control
        await advance(tester, 'Continue');
        expect(find.text('Everything under control.'), findsOneWidget);
        expect(
          find.textContaining('Your downloads. Your way.'),
          findsOneWidget,
        );
        expect(find.text('4 of 4'), findsOneWidget);
        expect(find.text('Get Started'), findsOneWidget);
        expect(find.byType(ControlVisual), findsOneWidget);
        expect(find.text('312 / 486 MB · 64%'), findsOneWidget);
        expect(find.text('Dolomites Dawn (4K)'), findsOneWidget);
        expect(find.text('Lofi Beats Coding'), findsOneWidget);
        expect(find.text('Queued #1'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Control ($label)');
      }
    },
  );

  testWidgets('system back steps back through onboarding from Android', (
    tester,
  ) async {
    useAndroid();
    setViewport(tester, const Size(390, 884));
    final store = MemoryOnboardingStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();

    // Back on the root Welcome step stays in onboarding and never skips it.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Everything you love. One place.'), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);
    expect(store.completed, isFalse);
    expect(store.writeCount, 0);

    await advance(tester, "Let's Begin");
    expect(find.text('One link away.'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Everything you love. One place.'), findsOneWidget);
    expect(find.text('One link away.'), findsNothing);

    await advance(tester, "Let's Begin");
    await advance(tester, 'Continue');
    expect(find.text('Make it yours.'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('One link away.'), findsOneWidget);
    expect(find.text('Make it yours.'), findsNothing);

    await advance(tester, 'Continue');
    await advance(tester, 'Continue');
    expect(find.text('Everything under control.'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Make it yours.'), findsOneWidget);
    expect(find.text('Everything under control.'), findsNothing);

    expect(store.completed, isFalse);
    expect(store.writeCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Skip and primary controls meet 44x44 touch targets on each step',
    (tester) async {
      setViewport(tester, const Size(390, 884));
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(onboardingForTheme(DownlyTheme.dark));
      await tester.pumpAndSettle();

      const steps = [
        (0, "Let's Begin", 'Onboarding step 1 of 4'),
        (1, 'Continue', 'Onboarding step 2 of 4'),
        (2, 'Continue', 'Onboarding step 3 of 4'),
        (3, 'Get Started', 'Onboarding step 4 of 4'),
      ];

      for (final (index, label, stepSemantics) in steps) {
        final skipButton = find.ancestor(
          of: find.text('Skip'),
          matching: find.byType(TextButton),
        );
        final primaryButton = find.ancestor(
          of: find.text(label),
          matching: find.byType(FilledButton),
        );

        expect(skipButton, findsOneWidget);
        expect(primaryButton, findsOneWidget);
        final skipSize = tester.getSize(skipButton);
        final primarySize = tester.getSize(primaryButton);
        expect(
          skipSize.width,
          greaterThanOrEqualTo(44),
          reason: 'Skip width on step ${index + 1}',
        );
        expect(
          skipSize.height,
          greaterThanOrEqualTo(44),
          reason: 'Skip height on step ${index + 1}',
        );
        expect(
          primarySize.width,
          greaterThanOrEqualTo(44),
          reason: 'Primary width on step ${index + 1}',
        );
        expect(
          primarySize.height,
          greaterThanOrEqualTo(44),
          reason: 'Primary height on step ${index + 1}',
        );
        expect(find.bySemanticsLabel(stepSemantics), findsOneWidget);
        expect(
          find.bySemanticsLabel('Skip'),
          findsOneWidget,
          reason: 'Accessible Skip on step ${index + 1}',
        );

        if (index < steps.length - 1) {
          await advance(tester, label);
        }
      }
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets('reduced motion disables Splash entrance animation', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      themedApp(theme: DownlyTheme.dark, home: const SplashScreen()),
    );
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('splash-entrance')), findsNothing);
    expect(assetImage('assets/images/splash_3d_dark.jpg'), findsOneWidget);
    expect(find.text('Downly'), findsOneWidget);
    expect(find.text('Your Media, Your Way.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion jumps between onboarding steps immediately', (
    tester,
  ) async {
    useAndroid();
    setViewport(tester, const Size(390, 884));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final store = MemoryOnboardingStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();
    expect(
      find.text('Everything you love. One place.').hitTestable(),
      findsOneWidget,
    );

    await tester.tap(find.text("Let's Begin"));
    await tester.pump();
    await tester.pump();
    expect(find.text('One link away.').hitTestable(), findsOneWidget);
    expect(
      find.text('Everything you love. One place.').hitTestable(),
      findsNothing,
    );

    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Make it yours.').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump();
    expect(
      find.text('Everything under control.').hitTestable(),
      findsOneWidget,
    );
    expect(find.byType(OnboardingFlowScreen), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(store.completed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('normal motion animates onboarding transitions before settling', (
    tester,
  ) async {
    useAndroid();
    setViewport(tester, const Size(390, 884));
    final store = MemoryOnboardingStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Let's Begin"));
    await tester.pump();
    expect(find.text('One link away.').hitTestable(), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('One link away.').hitTestable(), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('One link away.'), findsOneWidget);
  });

  testWidgets('Splash and all onboarding steps respect safe areas', (
    tester,
  ) async {
    useAndroid();
    setViewport(tester, const Size(390, 884));
    tester.view.padding = const FakeViewPadding(
      left: 12,
      top: 48,
      right: 12,
      bottom: 34,
    );
    addTearDown(tester.view.resetPadding);
    final store = MemoryOnboardingStore();

    await tester.pumpWidget(
      startupApp(
        store: store,
        splashDuration: const Duration(milliseconds: 900),
      ),
    );
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(tester.getTopLeft(find.text('Downly')).dy, greaterThanOrEqualTo(48));
    expect(
      tester.getBottomLeft(find.text('Your Media, Your Way.')).dy,
      lessThanOrEqualTo(884 - 34),
    );
    expect(tester.takeException(), isNull, reason: 'Splash with safe area');

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(find.text('Everything you love. One place.'), findsOneWidget);

    const steps = [
      (0, "Let's Begin"),
      (1, 'Continue'),
      (2, 'Continue'),
      (3, 'Get Started'),
    ];
    for (final (index, label) in steps) {
      final skipRect = tester.getRect(
        find.ancestor(of: find.text('Skip'), matching: find.byType(TextButton)),
      );
      final primaryRect = tester.getRect(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(FilledButton),
        ),
      );
      expect(
        skipRect.top,
        greaterThanOrEqualTo(48),
        reason: 'Skip top inset on step ${index + 1}',
      );
      expect(
        primaryRect.bottom,
        lessThanOrEqualTo(884 - 34),
        reason: 'Primary bottom inset on step ${index + 1}',
      );
      expect(
        primaryRect.left,
        greaterThanOrEqualTo(12),
        reason: 'Primary left inset on step ${index + 1}',
      );
      expect(
        primaryRect.right,
        lessThanOrEqualTo(390 - 12),
        reason: 'Primary right inset on step ${index + 1}',
      );
      expect(tester.takeException(), isNull, reason: 'Step ${index + 1}');

      if (index < steps.length - 1) {
        await advance(tester, label);
      }
    }
  });

  testWidgets(
    'Splash and onboarding fit 320, 360, 390, and 430 in Light and Dark',
    (tester) async {
      const viewportHeight = 884.0;
      const widths = [320.0, 360.0, 390.0, 430.0];

      for (final width in widths) {
        for (final theme in [DownlyTheme.light, DownlyTheme.dark]) {
          final reason = 'width $width ${theme.brightness}';
          setViewport(tester, Size(width, viewportHeight));

          await tester.pumpWidget(
            themedApp(theme: theme, home: const SplashScreen()),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Splash overflow ($reason)',
          );
          expect(find.text('Downly'), findsOneWidget);

          await tester.pumpWidget(
            onboardingForTheme(
              theme,
              key: ValueKey('onboarding-$width-${theme.brightness}'),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Welcome overflow ($reason)',
          );
          expect(find.text('Skip'), findsOneWidget);

          await advance(tester, "Let's Begin");
          expect(
            tester.takeException(),
            isNull,
            reason: 'Discovery overflow ($reason)',
          );

          await advance(tester, 'Continue');
          expect(
            tester.takeException(),
            isNull,
            reason: 'Freedom overflow ($reason)',
          );

          await advance(tester, 'Continue');
          expect(
            tester.takeException(),
            isNull,
            reason: 'Control overflow ($reason)',
          );
          expect(find.text('Get Started').hitTestable(), findsOneWidget);
          expect(find.text('Skip').hitTestable(), findsOneWidget);
        }
      }
    },
  );

  testWidgets(
    'Linux desktop onboarding uses a bounded two-column layout in both themes',
    (tester) async {
      useLinux();
      setViewport(tester, const Size(1280, 1024));

      for (final theme in [DownlyTheme.light, DownlyTheme.dark]) {
        final label = theme.brightness == Brightness.dark ? 'dark' : 'light';
        await tester.pumpWidget(
          onboardingForTheme(
            theme,
            key: ValueKey('desktop-onboarding-${theme.brightness}'),
          ),
        );
        await tester.pumpAndSettle();

        final steps = <(String, String, Type)>[
          ("Let's Begin", 'Everything you love. One place.', WelcomeVisual),
          ('Continue', 'One link away.', DiscoveryVisual),
          ('Continue', 'Make it yours.', FreedomVisual),
          ('Get Started', 'Everything under control.', ControlVisual),
        ];

        for (var index = 0; index < steps.length; index++) {
          final (action, headline, visualType) = steps[index];
          final visualRect = tester.getRect(find.byType(visualType));
          final headlineRect = tester.getRect(find.text(headline));

          expect(
            visualRect.width,
            lessThanOrEqualTo(480),
            reason:
                'Desktop visual stays bounded on step ${index + 1} ($label)',
          );
          expect(
            headlineRect.left,
            greaterThan(visualRect.right),
            reason:
                'Desktop step ${index + 1} uses two columns rather than a '
                'stretched mobile column ($label)',
          );

          final primaryRect = tester.getRect(
            find.ancestor(
              of: find.text(action),
              matching: find.byType(FilledButton),
            ),
          );
          expect(
            primaryRect.width,
            lessThanOrEqualTo(320),
            reason:
                'Desktop primary action is bounded on step ${index + 1} ($label)',
          );
          expect(find.text('Skip').hitTestable(), findsOneWidget);
          expect(find.text(action).hitTestable(), findsOneWidget);
          expect(
            tester.takeException(),
            isNull,
            reason: 'Desktop step ${index + 1} overflow ($label)',
          );

          if (index < steps.length - 1) {
            await advance(tester, action);
          }
        }
      }
    },
  );

  testWidgets(
    'resizing between narrow and wide Linux layouts preserves onboarding step',
    (tester) async {
      useLinux();
      setViewport(tester, const Size(390, 884));
      final store = MemoryOnboardingStore();

      await tester.pumpWidget(startupApp(store: store));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingFlowScreen), findsOneWidget);
      await advance(tester, "Let's Begin");
      expect(find.text('One link away.'), findsOneWidget);
      expect(find.byType(DiscoveryVisual), findsOneWidget);

      var visualRect = tester.getRect(find.byType(DiscoveryVisual));
      var headlineRect = tester.getRect(find.text('One link away.'));
      expect(
        headlineRect.top,
        greaterThan(visualRect.bottom),
        reason: 'Narrow Linux onboarding uses the single-column layout',
      );

      tester.view.physicalSize = const Size(1280, 1024);
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(OnboardingFlowScreen), findsOneWidget);
      expect(find.text('One link away.'), findsOneWidget);
      expect(find.text('Everything you love. One place.'), findsNothing);
      expect(store.readCount, 1);

      visualRect = tester.getRect(find.byType(DiscoveryVisual));
      headlineRect = tester.getRect(find.text('One link away.'));
      expect(
        headlineRect.left,
        greaterThan(visualRect.right),
        reason: 'Wide Linux onboarding uses the two-column layout',
      );

      tester.view.physicalSize = const Size(390, 884);
      await tester.pumpAndSettle();

      expect(find.text('One link away.'), findsOneWidget);
      expect(store.readCount, 1);
      visualRect = tester.getRect(find.byType(DiscoveryVisual));
      headlineRect = tester.getRect(find.text('One link away.'));
      expect(headlineRect.top, greaterThan(visualRect.bottom));

      await advance(tester, 'Continue');
      expect(find.text('Make it yours.'), findsOneWidget);
      await advance(tester, 'Continue');
      expect(find.text('Everything under control.'), findsOneWidget);
      await advance(tester, 'Get Started');

      expect(find.byType(OnboardingFlowScreen), findsNothing);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(store.completed, isTrue);
      expect(store.writeCount, 1);

      tester.view.physicalSize = const Size(1280, 1024);
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(MobileHomeScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('onboarding scrolls safely with safe areas on a short phone', (
    tester,
  ) async {
    useAndroid();
    setViewport(tester, const Size(320, 568));
    tester.view.padding = const FakeViewPadding(top: 44, bottom: 24);
    addTearDown(tester.view.resetPadding);
    final store = MemoryOnboardingStore();

    await tester.pumpWidget(startupApp(store: store));
    await tester.pumpAndSettle();

    const steps = [
      (0, "Let's Begin"),
      (1, 'Continue'),
      (2, 'Continue'),
      (3, 'Get Started'),
    ];
    for (final (index, label) in steps) {
      expect(
        find.text('Skip').hitTestable(),
        findsOneWidget,
        reason: 'Skip reachable on short viewport step ${index + 1}',
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'Short viewport overflow on step ${index + 1}',
      );
      if (index < steps.length - 1) {
        await advance(tester, label);
      }
    }
  });
}
