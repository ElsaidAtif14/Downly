import 'package:downly/core/widgets/app_navigation_item.dart';
import 'package:downly/core/widgets/app_sidebar_layout.dart';
import 'package:downly/features/dashboard/dashboard_screen.dart';
import 'package:downly/features/dashboard/mobile_home_screen.dart';
import 'package:downly/features/dashboard/widgets/mobile_bottom_navigation.dart';
import 'package:downly/features/downloads/downloads_screen.dart';
import 'package:downly/features/downloads/mobile_downloads_screen.dart';
import 'package:downly/features/history/history_screen.dart';
import 'package:downly/features/media_details/media_details_screen.dart';
import 'package:downly/features/playlists/playlists_screen.dart';
import 'package:downly/features/queue/queue_screen.dart';
import 'package:downly/features/settings/settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  const androidDpr = 2.625;
  const androidPortraitPhysical = Size(1080, 2400);
  const androidLandscapePhysical = Size(2400, 1080);

  void setPlatform(TargetPlatform platform) {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
  }

  void setViewport(
    WidgetTester tester,
    Size physicalSize, {
    double devicePixelRatio = 1,
  }) {
    tester.view.devicePixelRatio = devicePixelRatio;
    tester.view.physicalSize = physicalSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
  }

  testWidgets('Android phone portrait uses the Mobile Shell', (tester) async {
    setPlatform(TargetPlatform.android);
    setViewport(tester, androidPortraitPhysical, devicePixelRatio: androidDpr);
    await pumpApp(tester);

    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.byType(MobileBottomNavigation), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
    expect(find.byType(AppSidebarLayout), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Android phone landscape wider than 600px keeps the Mobile Shell across rotation',
    (tester) async {
      setPlatform(TargetPlatform.android);
      setViewport(
        tester,
        androidPortraitPhysical,
        devicePixelRatio: androidDpr,
      );
      await pumpApp(tester);

      await tester.enterText(
        find.byType(TextField),
        'https://example.com/rotation',
      );
      await tester.pump();

      tester.view.physicalSize = androidLandscapePhysical;
      await tester.pumpAndSettle();

      expect(
        tester.view.physicalSize.width / tester.view.devicePixelRatio,
        greaterThan(600),
      );
      expect(find.byType(MobileHomeScreen), findsOneWidget);
      expect(find.byType(MobileBottomNavigation), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(find.byType(AppSidebarLayout), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'https://example.com/rotation',
      );

      await tester.tap(
        find.descendant(
          of: find.byType(MobileBottomNavigation),
          matching: find.text('Downloads'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);
      expect(find.byType(DownloadsScreen), findsNothing);

      tester.view.physicalSize = androidPortraitPhysical;
      await tester.pumpAndSettle();
      expect(find.byType(MobileDownloadsScreen), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Android tablet keeps the existing width-based desktop shell', (
    tester,
  ) async {
    setPlatform(TargetPlatform.android);
    setViewport(tester, const Size(1600, 2560), devicePixelRatio: 2);
    await pumpApp(tester);

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(AppSidebarLayout), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);

    tester.view.physicalSize = const Size(2560, 1600);
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Linux and Windows desktop keep the Desktop Shell at normal dimensions',
    (tester) async {
      setPlatform(TargetPlatform.linux);
      setViewport(tester, const Size(1280, 1024));

      for (final platform in [TargetPlatform.linux, TargetPlatform.windows]) {
        debugDefaultTargetPlatformOverride = platform;
        await tester.pumpWidget(buildTestApp(key: UniqueKey()));
        await tester.pumpAndSettle();

        expect(
          find.byType(DashboardScreen),
          findsOneWidget,
          reason: '$platform desktop shell',
        );
        expect(find.byType(MobileHomeScreen), findsNothing);
        expect(find.byType(AppSidebarLayout), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$platform desktop');
      }
    },
  );

  testWidgets('desktop shell keeps the 600px width breakpoint', (tester) async {
    setPlatform(TargetPlatform.linux);
    setViewport(tester, const Size(599, 800));
    await pumpApp(tester);

    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);

    tester.view.physicalSize = const Size(600, 800);
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(AppSidebarLayout), findsOneWidget);
    expect(find.byType(MobileHomeScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'desktop sidebars scroll navigation without overflow at reduced height',
    (tester) async {
      setPlatform(TargetPlatform.linux);
      setViewport(tester, const Size(1280, 320));
      await pumpApp(tester);

      Future<void> expectSidebarUsable(String label) async {
        expect(find.byType(AppSidebarLayout), findsOneWidget, reason: label);
        final sidebar = find.byType(AppSidebarLayout);
        final scrollView = find.descendant(
          of: sidebar,
          matching: find.byType(SingleChildScrollView),
        );
        expect(scrollView, findsOneWidget, reason: label);
        final scrollable = find.descendant(
          of: scrollView,
          matching: find.byType(Scrollable),
        );
        expect(
          tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
          greaterThan(0),
          reason: '$label navigation should be scrollable',
        );

        final header = find.descendant(
          of: sidebar,
          matching: find.text('Downly'),
        );
        final footer = find.descendant(
          of: sidebar,
          matching: find.text('Appearance'),
        );
        expect(header, findsOneWidget, reason: label);
        expect(footer, findsOneWidget, reason: label);
        for (final finder in [header, footer]) {
          final rect = tester.getRect(finder);
          expect(rect.top, greaterThanOrEqualTo(0), reason: label);
          expect(rect.bottom, lessThanOrEqualTo(320), reason: label);
        }
        expect(tester.takeException(), isNull, reason: label);
      }

      Future<void> openSidebarItem(String label) async {
        final item = find.descendant(
          of: find.byType(AppSidebarLayout),
          matching: find.widgetWithText(AppNavigationItem, label),
        );
        expect(item, findsOneWidget, reason: 'sidebar $label');
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      await expectSidebarUsable('Dashboard');
      await openSidebarItem('Downloads');
      expect(find.byType(DownloadsScreen), findsOneWidget);
      await expectSidebarUsable('Downloads');
      await openSidebarItem('Queue');
      expect(find.byType(QueueScreen), findsOneWidget);
      await expectSidebarUsable('Queue');
      await openSidebarItem('Playlists');
      expect(find.byType(PlaylistsScreen), findsOneWidget);
      await expectSidebarUsable('Playlists');
      await openSidebarItem('History');
      expect(find.byType(HistoryScreen), findsOneWidget);
      await expectSidebarUsable('History');
      await openSidebarItem('Settings');
      expect(find.byType(SettingsScreen), findsOneWidget);
      await expectSidebarUsable('Settings');
      await openSidebarItem('Home');
      expect(find.byType(DashboardScreen), findsOneWidget);
      await expectSidebarUsable('Dashboard after return');

      await tester.ensureVisible(find.text('Analyze URL'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Analyze URL'));
      await tester.pumpAndSettle();
      expect(find.byType(MediaDetailsScreen), findsOneWidget);
      await expectSidebarUsable('Media details');
    },
  );
}
