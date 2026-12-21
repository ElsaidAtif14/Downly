import 'package:downly/app/app_theme.dart';
import 'package:downly/features/dashboard/widgets/dashboard_sidebar.dart';
import 'package:downly/features/downloads/downloads_screen.dart';
import 'package:downly/features/downloads/mobile_downloads_screen.dart';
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

  testWidgets('renders sample cards and statuses', (tester) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(home: MobileDownloadsScreen(onOpenHome: () {})),
    );
    expect(find.text('Downloads'), findsWidgets);
    expect(find.text('Flutter Impeller Deep Dive'), findsOneWidget);
    expect(find.text('Blender Geometry Nodes'), findsOneWidget);
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
    expect(find.text('Rust Async Internals'), findsOneWidget);
    expect(find.text('Active (4)'), findsOneWidget);
    expect(find.text('Queue (1)'), findsOneWidget);
    expect(
      find.text('Sample download activity · no real downloads are running'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('search, filter, and filtered empty state work', (tester) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(home: MobileDownloadsScreen(onOpenHome: () {})),
    );
    await tester.enterText(find.byType(TextField), 'Blender');
    await tester.pumpAndSettle();
    expect(find.text('Blender Geometry Nodes'), findsOneWidget);
    expect(find.text('Lofi Beats Coding'), findsNothing);
    await tester.tap(find.byTooltip('Filter downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Failed'));
    await tester.pumpAndSettle();
    expect(find.text('No matching downloads'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Blender Geometry Nodes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('local pause, retry, and remove actions update presentation', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(home: MobileDownloadsScreen(onOpenHome: () {})),
    );
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sample status changed'), findsOneWidget);
    expect(find.byTooltip('Resume'), findsWidgets);
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Retry shown as sample activity'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Remove').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('queue and empty queue state work', (tester) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(home: MobileDownloadsScreen(onOpenHome: () {})),
    );
    await tester.tap(find.text('Queue (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Dolomites Dawn (4K)'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing in this list yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('queue segment opens the dedicated Mobile Queue when connected', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MobileDownloadsScreen(
          onOpenHome: () {},
          onOpenQueue: () => opened++,
          queueCount: 2,
        ),
      ),
    );
    expect(find.text('Queue (2)'), findsOneWidget);
    await tester.tap(find.text('Queue (2)'));
    await tester.pumpAndSettle();
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light and dark layouts fit supported phone widths', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      for (final theme in [DownlyTheme.light, DownlyTheme.dark]) {
        setViewport(tester, Size(width, 884));
        await tester.pumpWidget(
          MaterialApp(
            theme: DownlyTheme.light,
            darkTheme: DownlyTheme.dark,
            themeMode: theme.brightness == Brightness.light
                ? ThemeMode.light
                : ThemeMode.dark,
            home: MobileDownloadsScreen(onOpenHome: () {}),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'width $width ${theme.brightness}',
        );
      }
    }
  });

  testWidgets('mobile navigation routes to Downloads and preserves desktop', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    expect(find.byType(MobileDownloadsScreen), findsNothing);
    await tester.tap(find.text('Downloads').last);
    await tester.pumpAndSettle();
    expect(find.byType(MobileDownloadsScreen), findsOneWidget);
    expect(find.byType(DownloadsScreen), findsNothing);

    tester.view.physicalSize = const Size(1280, 1024);
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    expect(find.byType(DashboardSidebar), findsNothing);
    expect(find.byType(MobileDownloadsScreen), findsNothing);
    expect(find.byType(DownloadsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
