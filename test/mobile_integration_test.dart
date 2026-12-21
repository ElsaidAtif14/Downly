import 'package:downly/app/app.dart';
import 'package:downly/app/app_theme.dart';
import 'package:downly/core/theme/app_colors.dart';
import 'package:downly/features/dashboard/mobile_home_screen.dart';
import 'package:downly/features/dashboard/widgets/mobile_bottom_navigation.dart';
import 'package:downly/features/downloads/downloads_screen.dart';
import 'package:downly/features/downloads/mobile_downloads_screen.dart';
import 'package:downly/features/empty_error_states/mobile_empty_error_states_screen.dart';
import 'package:downly/features/history/history_screen.dart';
import 'package:downly/features/history/mobile_history_screen.dart';
import 'package:downly/features/media_details/media_details_screen.dart';
import 'package:downly/features/media_details/mobile_media_details_screen.dart';
import 'package:downly/features/playlists/playlists_screen.dart';
import 'package:downly/features/queue/mobile_queue_screen.dart';
import 'package:downly/features/queue/queue_screen.dart';
import 'package:downly/features/settings/mobile_settings_screen.dart';
import 'package:downly/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Finder navItem(String label) => find.descendant(
    of: find.byType(MobileBottomNavigation),
    matching: find.text(label),
  );

  Future<void> tapNav(WidgetTester tester, String label) async {
    await tester.tap(navItem(label));
    await tester.pumpAndSettle();
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> resize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    await tester.pumpAndSettle();
  }

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    setViewport(tester, size);
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
  }

  void expectMinTouchTargets(WidgetTester tester, String label) {
    final finders = <Finder>[
      find.byType(IconButton),
      find.byType(TextButton),
      find.byType(FilledButton),
      find.byType(ChoiceChip),
      find.byType(Switch),
      find.byType(Checkbox),
      find.byType(TextField),
      find.byType(PopupMenuButton<String>),
      find.byType(ListTile),
    ];
    for (final finder in finders) {
      for (final element in finder.evaluate()) {
        final renderObject = element.renderObject;
        if (renderObject is! RenderBox || !renderObject.hasSize) continue;
        final size = renderObject.size;
        expect(
          size.width,
          greaterThanOrEqualTo(44),
          reason: '$label ${element.widget.runtimeType} width $size',
        );
        expect(
          size.height,
          greaterThanOrEqualTo(44),
          reason: '$label ${element.widget.runtimeType} height $size',
        );
      }
    }
  }

  testWidgets('Home to Media Details and Back returns to Home with URL state', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 884));

    await tester.enterText(find.byType(TextField), 'https://example.com/media');
    await tester.pump();
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();

    expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);
    expect(find.byType(MobileHomeScreen, skipOffstage: false), findsOneWidget);
    expect(
      tester
          .widget<MobileMediaDetailsScreen>(
            find.byType(MobileMediaDetailsScreen),
          )
          .sourceUrl,
      'https://example.com/media',
    );

    await tester.tap(find.byTooltip('Back to Home'));
    await tester.pumpAndSettle();

    expect(find.byType(MobileMediaDetailsScreen), findsNothing);
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.text('What would you like to download?'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'https://example.com/media',
    );
    expect(find.byTooltip('Clear URL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home to Downloads to Queue and Back returns to Downloads', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 884));

    await tapNav(tester, 'Downloads');
    expect(find.byType(MobileDownloadsScreen), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);
    expect(find.text('Queue (2)'), findsOneWidget);

    await tester.tap(find.text('Queue (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileQueueScreen), findsOneWidget);
    expect(find.byType(MobileDownloadsScreen), findsNothing);
    expect(find.text('Max 2 active'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to Downloads'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileDownloadsScreen), findsOneWidget);
    expect(find.byType(MobileQueueScreen), findsNothing);
    expect(find.text('Queue (2)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Home connects to Downloads, History, and Settings through every entry',
    (tester) async {
      await pumpApp(tester, const Size(390, 884));

      await tester.tap(find.widgetWithText(TextButton, 'See all (2)'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);

      await tapNav(tester, 'History');
      expect(find.byType(MobileHistoryScreen), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);

      await tapNav(tester, 'Settings');
      expect(find.byType(MobileSettingsScreen), findsOneWidget);
      expect(find.text('General'), findsOneWidget);

      await tapNav(tester, 'Home');
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(MobileSettingsScreen), findsNothing);

      await tester.tap(find.widgetWithText(TextButton, 'History'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileHistoryScreen), findsOneWidget);

      await tapNav(tester, 'Home');
      await tapNav(tester, 'Settings');
      expect(find.byType(MobileSettingsScreen), findsOneWidget);

      await tapNav(tester, 'Downloads');
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);

      await tapNav(tester, 'Home');
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'system back pops secondary screens and returns tabs to Home without hijacking',
    (tester) async {
      await pumpApp(tester, const Size(390, 884));

      await systemBack(tester);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.text('What would you like to download?'), findsOneWidget);

      await tapNav(tester, 'Downloads');
      await systemBack(tester);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(MobileDownloadsScreen), findsNothing);

      await tapNav(tester, 'Downloads');
      await tester.tap(find.text('Queue (2)'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileQueueScreen), findsOneWidget);
      await systemBack(tester);
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);
      expect(find.byType(MobileQueueScreen), findsNothing);
      await systemBack(tester);
      expect(find.byType(MobileHomeScreen), findsOneWidget);

      await tapNav(tester, 'History');
      await systemBack(tester);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(MobileHistoryScreen), findsNothing);

      await tapNav(tester, 'Settings');
      await systemBack(tester);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(MobileSettingsScreen), findsNothing);

      // Downloads, History, and Settings remain cached offstage. System back
      // on Home must not be handled by any of those offstage screens.
      await systemBack(tester);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(MobileDownloadsScreen), findsNothing);
      expect(find.byType(MobileHistoryScreen), findsNothing);
      expect(find.byType(MobileSettingsScreen), findsNothing);

      await tapNav(tester, 'Downloads');
      await systemBack(tester);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(MobileDownloadsScreen), findsNothing);

      await tester.enterText(
        find.byType(TextField),
        'https://example.com/system-back',
      );
      await tester.pump();
      await tester.tap(find.text('Analyze URL'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
      await systemBack(tester);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(MobileMediaDetailsScreen), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'https://example.com/system-back',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tab screens preserve local state across tab switches', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 884));

    await tester.enterText(find.byType(TextField), 'https://example.com/state');
    await tester.pump();

    await tapNav(tester, 'Downloads');
    await tester.enterText(find.byType(TextField), 'Blender');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filter downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paused'));
    await tester.pumpAndSettle();
    expect(find.text('Blender Geometry Nodes'), findsOneWidget);
    expect(find.text('Flutter Impeller Deep Dive'), findsNothing);

    await tapNav(tester, 'History');
    await tester.enterText(find.byType(TextField), 'Lofi');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Audio'));
    await tester.pumpAndSettle();
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K)'), findsNothing);

    await tapNav(tester, 'Settings');
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('German'));
    await tester.pumpAndSettle();
    expect(find.text('German'), findsOneWidget);
    final notificationSwitch = find.byType(Switch).first;
    expect(tester.widget<Switch>(notificationSwitch).value, isTrue);
    await tester.tap(notificationSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);

    await tapNav(tester, 'Home');
    expect(find.text('What would you like to download?'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'https://example.com/state',
    );
    expect(find.byTooltip('Clear URL'), findsOneWidget);

    await tapNav(tester, 'Downloads');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Blender',
    );
    expect(find.text('Blender Geometry Nodes'), findsOneWidget);
    expect(find.text('Flutter Impeller Deep Dive'), findsNothing);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Blender Geometry Nodes'), findsOneWidget);
    expect(find.text('Flutter Impeller Deep Dive'), findsNothing);
    expect(find.text('Lofi Beats Coding'), findsNothing);

    await tapNav(tester, 'History');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Lofi',
    );
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K)'), findsNothing);
    expect(
      tester
          .widget<ChoiceChip>(
            find.ancestor(
              of: find.text('Audio'),
              matching: find.byType(ChoiceChip),
            ),
          )
          .selected,
      isTrue,
    );

    await tapNav(tester, 'Settings');
    expect(find.text('German'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pushed Queue and Media Details retain edits when reopened', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 884));

    await tapNav(tester, 'Downloads');
    await tester.tap(find.text('Queue (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Dolomites Dawn (4K HDR)'), findsOneWidget);
    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Dolomites Dawn (4K HDR)'), findsNothing);
    expect(find.text('Ambient Synthwave Mix'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to Downloads'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Queue (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileQueueScreen), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K HDR)'), findsNothing);
    expect(find.text('Ambient Synthwave Mix'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to Downloads'));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Home');
    await tester.enterText(
      find.byType(TextField),
      'https://example.com/details-state',
    );
    await tester.pump();
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('1080p HD'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1080p HD'));
    await tester.pumpAndSettle();
    expect(find.text('Download 1080p MP4'), findsOneWidget);
    expect(find.text('MP4 · H.264 · 30fps'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to Home'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'https://example.com/details-state',
    );

    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
    expect(find.text('Download 1080p MP4'), findsOneWidget);
    expect(find.text('MP4 · H.264 · 30fps'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Downloads and History overlays close before screen back', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 1000));

    await tapNav(tester, 'Downloads');
    await tester.tap(find.byTooltip('Filter downloads'));
    await tester.pumpAndSettle();
    expect(find.text('All statuses'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('All statuses'), findsNothing);
    expect(find.byType(MobileDownloadsScreen), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);
    await systemBack(tester);
    expect(find.byType(MobileHomeScreen), findsOneWidget);

    await tapNav(tester, 'History');
    await tester.tap(find.byTooltip('Filter history'));
    await tester.pumpAndSettle();
    expect(find.text('Show results'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('Show results'), findsNothing);
    expect(find.byType(MobileHistoryScreen), findsOneWidget);
    expect(find.text('126 saved'), findsOneWidget);

    await tester.tap(find.byTooltip('History actions'));
    await tester.pumpAndSettle();
    expect(find.text('Clear history'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('Clear history'), findsNothing);
    expect(find.byType(MobileHistoryScreen), findsOneWidget);

    await tester.tap(find.byTooltip('History actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    expect(find.text('Clear history?'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('Clear history?'), findsNothing);
    expect(find.byType(MobileHistoryScreen), findsOneWidget);
    expect(find.text('126 saved'), findsOneWidget);

    await systemBack(tester);
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings and Media Details sheets close before screen back', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 1000));

    await tapNav(tester, 'Settings');
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    expect(find.text('System'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('System'), findsNothing);
    expect(find.byType(MobileSettingsScreen), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
    await systemBack(tester);
    expect(find.byType(MobileHomeScreen), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'https://example.com/sheet-back',
    );
    await tester.pump();
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Video format & codec'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Video format & codec'));
    await tester.pumpAndSettle();
    expect(find.text('WebM · VP9 · 60fps'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('WebM · VP9 · 60fps'), findsNothing);
    expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);

    await systemBack(tester);
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Empty and Error States route retries honestly and Add download returns Home',
    (tester) async {
      await pumpApp(tester, const Size(390, 1000));
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );

      navigator.pushNamed(DownlyApp.emptyErrorStatesRoute);
      await tester.pumpAndSettle();
      expect(find.byType(MobileEmptyErrorStatesScreen), findsOneWidget);
      expect(find.text('Empty & error states'), findsOneWidget);
      expect(find.text('No active downloads'), findsOneWidget);
      expect(find.text('Invalid or unsupported URL'), findsOneWidget);
      expect(find.text('No internet connection'), findsOneWidget);

      await tester.ensureVisible(find.text('Retry connection'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry connection'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Connection retry is not connected. No network request was made.',
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Add download'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Add download'));
      await tester.pumpAndSettle();

      expect(find.byType(MobileEmptyErrorStatesScreen), findsNothing);
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.text('What would you like to download?'), findsOneWidget);
      expect(navigator.canPop(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Empty and Error States route Back and system back pop to the underlying screen',
    (tester) async {
      await pumpApp(tester, const Size(390, 1000));
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );

      navigator.pushNamed(DownlyApp.emptyErrorStatesRoute);
      await tester.pumpAndSettle();
      expect(find.byType(MobileEmptyErrorStatesScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Back to Home'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileEmptyErrorStatesScreen), findsNothing);
      expect(find.byType(MobileHomeScreen), findsOneWidget);

      await tapNav(tester, 'Settings');
      expect(find.byType(MobileSettingsScreen), findsOneWidget);
      navigator.pushNamed(DownlyApp.emptyErrorStatesRoute);
      await tester.pumpAndSettle();
      await systemBack(tester);
      expect(find.byType(MobileEmptyErrorStatesScreen), findsNothing);
      expect(find.byType(MobileSettingsScreen), findsOneWidget);
      expect(find.byType(MobileHomeScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'bottom navigation semantics expose plain labels, selected state, and no-op selected taps',
    (tester) async {
      await pumpApp(tester, const Size(390, 884));
      final semanticsHandle = tester.ensureSemantics();
      try {
        expect(
          tester.getSemantics(navItem('Home')),
          isSemantics(
            label: 'Home',
            isButton: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
        for (final label in ['Downloads', 'History', 'Settings']) {
          final node = tester.getSemantics(navItem(label));
          expect(node.label, label);
          expect(
            node,
            isSemantics(
              label: label,
              isButton: true,
              isSelected: false,
              hasTapAction: true,
            ),
          );
        }
        final labels = tester
            .widgetList<Semantics>(
              find.descendant(
                of: find.byType(MobileBottomNavigation),
                matching: find.byType(Semantics),
              ),
            )
            .map((semantics) => semantics.properties.label)
            .whereType<String>();
        expect(
          labels.where((label) => label.contains('not available yet')),
          isEmpty,
        );

        await tapNav(tester, 'Downloads');
        expect(
          tester.getSemantics(navItem('Downloads')),
          isSemantics(
            label: 'Downloads',
            isButton: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(navItem('Home')),
          isSemantics(label: 'Home', isSelected: false),
        );
      } finally {
        semanticsHandle.dispose();
      }

      await tester.enterText(find.byType(TextField), 'Blender');
      await tester.pumpAndSettle();
      await tapNav(tester, 'Downloads');
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);
      expect(find.textContaining('not implemented yet'), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'Blender',
      );

      await tapNav(tester, 'History');
      await tapNav(tester, 'History');
      expect(find.byType(MobileHistoryScreen), findsOneWidget);
      expect(find.byType(MobileSettingsScreen), findsNothing);
      expect(find.textContaining('not implemented yet'), findsNothing);

      await tapNav(tester, 'Settings');
      await tapNav(tester, 'Settings');
      expect(find.byType(MobileSettingsScreen), findsOneWidget);
      expect(find.textContaining('not implemented yet'), findsNothing);

      await tapNav(tester, 'Home');
      await tapNav(tester, 'Home');
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.textContaining('not implemented yet'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  test('V1 theme tokens and typography are wired for Light and Dark', () {
    final cases = <(ThemeData, Brightness, Color, Color, Color, Color, Color)>[
      (
        DownlyTheme.light,
        Brightness.light,
        AppColors.lightPrimary,
        AppColors.lightSecondary,
        AppColors.lightOnSurface,
        AppColors.lightSurface,
        AppColors.lightSurfaceElevated,
      ),
      (
        DownlyTheme.dark,
        Brightness.dark,
        AppColors.darkPrimary,
        AppColors.darkSecondary,
        AppColors.darkOnSurface,
        AppColors.darkSurface,
        AppColors.darkSurfaceElevated,
      ),
    ];

    for (final (
          theme,
          brightness,
          primary,
          secondary,
          foreground,
          surface,
          elevated,
        )
        in cases) {
      expect(theme.brightness, brightness);
      expect(theme.colorScheme.primary, primary);
      expect(theme.colorScheme.secondary, secondary);
      expect(theme.colorScheme.onSurface, foreground);
      expect(theme.colorScheme.surface, surface);
      expect(theme.colorScheme.surfaceContainerLow, surface);
      expect(theme.colorScheme.surfaceContainer, elevated);
      expect(theme.colorScheme.surfaceContainerHighest, elevated);
      expect(
        theme.colorScheme.onSurfaceVariant,
        brightness == Brightness.dark
            ? AppColors.darkOnSurfaceMuted
            : AppColors.lightOnSurfaceMuted,
      );
      expect(
        theme.colorScheme.outlineVariant,
        brightness == Brightness.dark
            ? AppColors.darkOutlineSubtle
            : AppColors.lightOutlineSubtle,
      );
      expect(theme.dividerColor, theme.colorScheme.outlineVariant);

      expect(theme.textTheme.headlineSmall?.fontFamily, 'Inter');
      expect(theme.textTheme.headlineSmall?.fontSize, 28);
      expect(theme.textTheme.headlineSmall?.fontWeight, FontWeight.w700);
      expect(theme.textTheme.headlineSmall?.height, 36 / 28);
      expect(theme.textTheme.headlineSmall?.letterSpacing, -0.25);
      expect(theme.textTheme.headlineSmall?.color, foreground);

      expect(theme.textTheme.titleSmall?.fontFamily, 'Inter');
      expect(theme.textTheme.titleSmall?.fontSize, 14);
      expect(theme.textTheme.titleSmall?.fontWeight, FontWeight.w600);
      expect(theme.textTheme.titleSmall?.height, 20 / 14);
      expect(theme.textTheme.titleSmall?.color, foreground);

      expect(theme.textTheme.titleMedium?.fontFamily, 'Inter');
      expect(theme.textTheme.bodySmall?.fontFamily, 'Inter');
      expect(theme.textTheme.labelMedium?.color, foreground);
    }
  });

  testWidgets(
    'interactive controls meet 44x44 touch targets across screens and sheets',
    (tester) async {
      await pumpApp(tester, const Size(390, 884));

      await tester.enterText(
        find.byType(TextField),
        'https://example.com/touch',
      );
      await tester.pumpAndSettle();
      expectMinTouchTargets(tester, 'Home');

      await tapNav(tester, 'Downloads');
      expectMinTouchTargets(tester, 'Downloads');
      await tester.tap(find.byTooltip('Filter downloads'));
      await tester.pumpAndSettle();
      expectMinTouchTargets(tester, 'Downloads filter sheet');
      await tester.tap(find.text('All statuses'));
      await tester.pumpAndSettle();

      final queueSegment = find
          .ancestor(of: find.text('Queue (2)'), matching: find.byType(InkWell))
          .first;
      final segmentSize = tester.getSize(queueSegment);
      expect(segmentSize.width, greaterThanOrEqualTo(44));
      expect(segmentSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.text('Queue (2)'));
      await tester.pumpAndSettle();
      expectMinTouchTargets(tester, 'Queue');
      await tester.tap(find.byTooltip('Back to Downloads'));
      await tester.pumpAndSettle();

      await tapNav(tester, 'History');
      expectMinTouchTargets(tester, 'History');
      await tester.tap(find.byTooltip('Filter history'));
      await tester.pumpAndSettle();
      expectMinTouchTargets(tester, 'History filter sheet');
      await tester.tap(find.text('Show results'));
      await tester.pumpAndSettle();

      await tapNav(tester, 'Settings');
      expectMinTouchTargets(tester, 'Settings');
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      expectMinTouchTargets(tester, 'Settings theme sheet');
      await systemBack(tester);

      await tapNav(tester, 'Home');
      await tester.tap(find.text('Analyze URL'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
      expectMinTouchTargets(tester, 'Media Details');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('mobile screens do not duplicate cached instances', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 884));

    await tapNav(tester, 'Downloads');
    await tapNav(tester, 'History');
    await tapNav(tester, 'Settings');
    await tapNav(tester, 'Downloads');
    await tapNav(tester, 'History');
    await tapNav(tester, 'Home');

    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.byType(MobileDownloadsScreen), findsNothing);
    expect(find.byType(MobileHistoryScreen), findsNothing);
    expect(find.byType(MobileSettingsScreen), findsNothing);
    expect(find.byType(MobileHomeScreen, skipOffstage: false), findsOneWidget);
    expect(
      find.byType(MobileDownloadsScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.byType(MobileHistoryScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.byType(MobileSettingsScreen, skipOffstage: false),
      findsOneWidget,
    );

    await tapNav(tester, 'Downloads');
    await tester.tap(find.text('Queue (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileQueueScreen, skipOffstage: false), findsOneWidget);
    await tester.tap(find.byTooltip('Back to Downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Queue (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileQueueScreen, skipOffstage: false), findsOneWidget);
    await tester.tap(find.byTooltip('Back to Downloads'));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Home');
    await tester.enterText(
      find.byType(TextField),
      'https://example.com/no-duplicates',
    );
    await tester.pump();
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();
    expect(
      find.byType(MobileMediaDetailsScreen, skipOffstage: false),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Back to Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();
    expect(
      find.byType(MobileMediaDetailsScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'mobile routes map to desktop screens and back across the 600px breakpoint',
    (tester) async {
      await pumpApp(tester, const Size(390, 884));

      await tapNav(tester, 'Downloads');
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(DownloadsScreen), findsOneWidget);
      expect(find.byType(MobileDownloadsScreen), findsNothing);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);
      expect(find.byType(DownloadsScreen), findsNothing);

      await tester.tap(find.text('Queue (2)'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileQueueScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(QueueScreen), findsOneWidget);
      expect(find.byType(MobileQueueScreen), findsNothing);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileQueueScreen), findsOneWidget);
      expect(find.byType(QueueScreen), findsNothing);
      await tester.tap(find.byTooltip('Back to Downloads'));
      await tester.pumpAndSettle();

      await tapNav(tester, 'History');
      expect(find.byType(MobileHistoryScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(HistoryScreen), findsOneWidget);
      expect(find.byType(MobileHistoryScreen), findsNothing);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileHistoryScreen), findsOneWidget);
      expect(find.byType(HistoryScreen), findsNothing);

      await tapNav(tester, 'Settings');
      expect(find.byType(MobileSettingsScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(MobileSettingsScreen), findsNothing);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileSettingsScreen), findsOneWidget);
      expect(find.byType(SettingsScreen), findsNothing);

      await tapNav(tester, 'Home');
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.text('Ready to download'), findsOneWidget);
      expect(find.byType(MobileHomeScreen), findsNothing);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileHomeScreen), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'https://example.com/responsive',
      );
      await tester.pump();
      await tester.tap(find.text('Analyze URL'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(MediaDetailsScreen), findsOneWidget);
      expect(find.byType(MobileMediaDetailsScreen), findsNothing);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
      expect(find.byType(MediaDetailsScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'desktop routes map to mobile screens when narrowed without regressing desktop',
    (tester) async {
      await pumpApp(tester, const Size(1280, 1024));
      expect(find.text('Ready to download'), findsOneWidget);
      expect(find.byType(MobileHomeScreen, skipOffstage: false), findsNothing);

      Future<void> openDesktop(String label) async {
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
      }

      Future<void> returnDesktopHome() async {
        await tester.tap(find.text('Home').first);
        await tester.pumpAndSettle();
        expect(find.text('Ready to download'), findsOneWidget);
      }

      await openDesktop('Downloads');
      expect(find.byType(DownloadsScreen), findsOneWidget);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(DownloadsScreen), findsOneWidget);
      await returnDesktopHome();

      await openDesktop('Queue');
      expect(find.byType(QueueScreen), findsOneWidget);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileQueueScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(QueueScreen), findsOneWidget);
      await returnDesktopHome();

      await openDesktop('History');
      expect(find.byType(HistoryScreen), findsOneWidget);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileHistoryScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(HistoryScreen), findsOneWidget);
      await returnDesktopHome();

      await openDesktop('Settings');
      expect(find.byType(SettingsScreen), findsOneWidget);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileSettingsScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(SettingsScreen), findsOneWidget);
      await returnDesktopHome();

      await openDesktop('Playlists');
      expect(find.byType(PlaylistsScreen), findsOneWidget);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(PlaylistsScreen), findsNothing);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(PlaylistsScreen), findsOneWidget);
      await returnDesktopHome();

      await tester.tap(find.text('Analyze URL'));
      await tester.pumpAndSettle();
      expect(find.byType(MediaDetailsScreen), findsOneWidget);
      await resize(tester, const Size(390, 884));
      expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
      await resize(tester, const Size(1280, 1024));
      expect(find.byType(MediaDetailsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'integrated Light and Dark journeys fit 320, 360, 390, and 430 widths',
    (tester) async {
      for (final width in [320.0, 360.0, 390.0, 430.0]) {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          final reason = 'width $width $mode';
          setViewport(tester, Size(width, 884));
          await tester.pumpWidget(buildTestApp(key: UniqueKey()));
          await tester.pumpAndSettle();
          expect(
            Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
            Brightness.dark,
            reason: reason,
          );

          if (mode == ThemeMode.light) {
            await tapNav(tester, 'Settings');
            await tester.tap(find.text('Theme'));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Light'));
            await tester.pumpAndSettle();
          }
          expect(
            Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
            mode == ThemeMode.light ? Brightness.light : Brightness.dark,
            reason: reason,
          );
          expect(tester.takeException(), isNull, reason: reason);

          if (mode == ThemeMode.light) {
            await tapNav(tester, 'Home');
          }
          expect(find.byType(MobileHomeScreen), findsOneWidget, reason: reason);

          await tapNav(tester, 'Downloads');
          expect(
            find.byType(MobileDownloadsScreen),
            findsOneWidget,
            reason: reason,
          );
          await tester.tap(find.text('Queue (2)'));
          await tester.pumpAndSettle();
          expect(
            find.byType(MobileQueueScreen),
            findsOneWidget,
            reason: reason,
          );
          await tester.tap(find.byTooltip('Back to Downloads'));
          await tester.pumpAndSettle();
          expect(
            find.byType(MobileDownloadsScreen),
            findsOneWidget,
            reason: reason,
          );
          expect(tester.takeException(), isNull, reason: reason);

          await tapNav(tester, 'History');
          expect(
            find.byType(MobileHistoryScreen),
            findsOneWidget,
            reason: reason,
          );
          await tapNav(tester, 'Settings');
          expect(
            find.byType(MobileSettingsScreen),
            findsOneWidget,
            reason: reason,
          );
          await tapNav(tester, 'Home');
          expect(find.byType(MobileHomeScreen), findsOneWidget, reason: reason);
          expect(tester.takeException(), isNull, reason: reason);

          await tester.enterText(
            find.byType(TextField),
            'https://example.com/$width',
          );
          await tester.pump();
          await tester.tap(find.text('Analyze URL'));
          await tester.pumpAndSettle();
          expect(
            find.byType(MobileMediaDetailsScreen),
            findsOneWidget,
            reason: reason,
          );
          expect(tester.takeException(), isNull, reason: reason);

          await tester.tap(find.byTooltip('Back to Home'));
          await tester.pumpAndSettle();
          expect(find.byType(MobileHomeScreen), findsOneWidget, reason: reason);
          expect(tester.takeException(), isNull, reason: reason);
        }
      }
    },
  );

  testWidgets('sheets and dialogs fit 320px width in Light and Dark themes', (
    tester,
  ) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final reason = '320 $mode';
      setViewport(tester, const Size(320, 884));
      await tester.pumpWidget(buildTestApp(key: UniqueKey()));
      await tester.pumpAndSettle();

      await tapNav(tester, 'Downloads');
      await tester.tap(find.byTooltip('Filter downloads'));
      await tester.pumpAndSettle();
      expect(find.text('All statuses'), findsOneWidget, reason: reason);
      expect(tester.takeException(), isNull, reason: reason);
      await systemBack(tester);

      await tapNav(tester, 'History');
      await tester.tap(find.byTooltip('Filter history'));
      await tester.pumpAndSettle();
      expect(find.text('Show results'), findsOneWidget, reason: reason);
      expect(tester.takeException(), isNull, reason: reason);
      await systemBack(tester);

      await tester.tap(find.byTooltip('History actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear history'));
      await tester.pumpAndSettle();
      expect(find.text('Clear history?'), findsOneWidget, reason: reason);
      expect(tester.takeException(), isNull, reason: reason);
      await systemBack(tester);

      await tapNav(tester, 'Settings');
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      if (mode == ThemeMode.light) {
        await tester.tap(find.text('Light'));
      } else {
        await tester.tap(find.text('Dark').last);
      }
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        mode == ThemeMode.light ? Brightness.light : Brightness.dark,
        reason: reason,
      );
      expect(tester.takeException(), isNull, reason: reason);

      await tapNav(tester, 'Home');
      await tester.enterText(
        find.byType(TextField),
        'https://example.com/sheet-$mode',
      );
      await tester.pump();
      await tester.tap(find.text('Analyze URL'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Video format & codec'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Video format & codec'));
      await tester.pumpAndSettle();
      expect(find.text('WebM · VP9 · 60fps'), findsOneWidget, reason: reason);
      expect(tester.takeException(), isNull, reason: reason);
      await systemBack(tester);

      await tester.tap(find.byTooltip('Back to Home'));
      await tester.pumpAndSettle();
      expect(find.byType(MobileHomeScreen), findsOneWidget, reason: reason);
      expect(tester.takeException(), isNull, reason: reason);
    }
  });
}
