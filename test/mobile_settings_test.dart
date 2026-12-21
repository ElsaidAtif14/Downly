import 'package:downly/app/app_theme.dart';
import 'package:downly/features/dashboard/widgets/mobile_bottom_navigation.dart';
import 'package:downly/features/settings/mobile_settings_screen.dart';
import 'package:downly/features/settings/settings_screen.dart';
import 'package:downly/features/settings/widgets/mobile_settings_group.dart';
import 'package:downly/features/settings/widgets/settings_sidebar.dart';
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

  testWidgets(
    'renders only the mobile reference sections and sample settings',
    (tester) async {
      setViewport(tester, const Size(390, 889));
      await tester.pumpWidget(
        MaterialApp(
          home: MobileSettingsScreen(
            themeMode: ThemeMode.dark,
            onThemeModeChanged: (_) {},
            onOpenHome: () {},
            onOpenDownloads: () {},
            onOpenHistory: () {},
          ),
        ),
      );
      final screenContext = tester.element(find.byType(MobileSettingsScreen));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.data == 'Settings' &&
              widget.style == Theme.of(screenContext).textTheme.headlineSmall,
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MobileBottomNavigation),
          matching: find.text('Settings'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MobileSettingsGroup),
          matching: find.text('General'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MobileSettingsGroup),
          matching: find.text('Downloads'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MobileSettingsGroup),
          matching: find.text('Engine & Advanced'),
        ),
        findsOneWidget,
      );
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Default folder'), findsOneWidget);
      expect(find.text('Default quality'), findsOneWidget);
      expect(find.text('Concurrent downloads'), findsOneWidget);
      expect(find.text('yt-dlp & FFmpeg'), findsOneWidget);
      expect(find.text('Proxy & network'), findsOneWidget);
      expect(find.text('About'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'System, Light, and Dark selection calls the shared theme callback',
    (tester) async {
      setViewport(tester, const Size(390, 889));
      final modes = <ThemeMode>[];
      await tester.pumpWidget(
        MaterialApp(
          home: MobileSettingsScreen(
            themeMode: ThemeMode.dark,
            onThemeModeChanged: modes.add,
            onOpenHome: () {},
            onOpenDownloads: () {},
            onOpenHistory: () {},
          ),
        ),
      );
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      expect(find.text('System'), findsOneWidget);
      await tester.tap(find.text('System'));
      await tester.pumpAndSettle();
      expect(modes.last, ThemeMode.system);
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(modes.last, ThemeMode.light);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('theme changes propagate through the app and back to Home', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 889));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.byType(MobileSettingsScreen), findsOneWidget);
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.light,
    );
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.light,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'language, quality, concurrency, and notification controls update locally',
    (tester) async {
      setViewport(tester, const Size(390, 889));
      await tester.pumpWidget(
        MaterialApp(
          home: MobileSettingsScreen(
            themeMode: ThemeMode.dark,
            onThemeModeChanged: (_) {},
            onOpenHome: () {},
            onOpenDownloads: () {},
            onOpenHistory: () {},
          ),
        ),
      );
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('German'));
      await tester.pumpAndSettle();
      expect(find.text('German'), findsOneWidget);
      await tester.ensureVisible(find.text('Default quality'));
      await tester.tap(find.text('Default quality'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('720p HD'));
      await tester.pumpAndSettle();
      expect(find.text('720p HD'), findsOneWidget);
      await tester.ensureVisible(find.text('Concurrent downloads'));
      await tester.tap(find.text('Concurrent downloads'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('4 simultaneous tasks'));
      await tester.pumpAndSettle();
      expect(find.text('Max 4 active tasks'), findsOneWidget);
      final notificationSwitch = find.byType(Switch).first;
      expect(tester.widget<Switch>(notificationSwitch).value, isTrue);
      await tester.tap(notificationSwitch);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('placeholder actions are explicit about unavailable operations', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 889));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileSettingsScreen(
          themeMode: ThemeMode.dark,
          onThemeModeChanged: (_) {},
          onOpenHome: () {},
          onOpenDownloads: () {},
          onOpenHistory: () {},
        ),
      ),
    );
    await tester.tap(find.text('Default folder'));
    await tester.pumpAndSettle();
    expect(
      find.text('Folder browsing is not connected; nothing was changed.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Check'));
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(
      find.text('Engine update check is not connected; nothing was changed.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Proxy & network'));
    await tester.tap(find.text('Proxy & network'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('no network engine is connected'),
      findsOneWidget,
    );
    await tester.tap(find.text('5 retries · 60s socket timeout'));
    await tester.pumpAndSettle();
    expect(find.text('Direct connection · 5 retries'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings scroll and fit both themes at supported widths', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      for (final theme in [DownlyTheme.light, DownlyTheme.dark]) {
        setViewport(tester, Size(width, 889));
        await tester.pumpWidget(
          MaterialApp(
            theme: DownlyTheme.light,
            darkTheme: DownlyTheme.dark,
            themeMode: theme.brightness == Brightness.light
                ? ThemeMode.light
                : ThemeMode.dark,
            home: MobileSettingsScreen(
              themeMode: ThemeMode.dark,
              onThemeModeChanged: (_) {},
              onOpenHome: () {},
              onOpenDownloads: () {},
              onOpenHistory: () {},
            ),
          ),
        );
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -700),
        );
        await tester.pumpAndSettle();
        expect(find.text('Proxy & network'), findsOneWidget);
        expect(
          tester.takeException(),
          isNull,
          reason: '$width ${theme.brightness}',
        );
      }
    }
  });

  testWidgets(
    'mobile navigation opens Settings and Desktop Settings remains unchanged',
    (tester) async {
      setViewport(tester, const Size(390, 889));
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings').last);
      await tester.pumpAndSettle();
      expect(find.byType(MobileSettingsScreen), findsOneWidget);
      expect(find.byType(SettingsScreen), findsNothing);
      tester.view.physicalSize = const Size(1280, 1024);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(SettingsSidebar), findsOneWidget);
      expect(find.byType(MobileSettingsScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
