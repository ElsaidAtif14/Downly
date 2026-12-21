import 'package:downly/app/app_theme.dart';
import 'package:downly/features/downloads/mobile_downloads_screen.dart';
import 'package:downly/features/queue/mobile_queue_screen.dart';
import 'package:downly/features/queue/queue_screen.dart';
import 'package:downly/features/queue/widgets/mobile_queue_item_card.dart';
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

  testWidgets('renders the Mobile Queue header and sample cards', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      const MaterialApp(home: MobileQueueScreen(onBack: _noop)),
    );

    expect(find.text('Queue'), findsOneWidget);
    expect(find.text('Max 2 active'), findsOneWidget);
    expect(find.byTooltip('Back to Downloads'), findsOneWidget);
    expect(find.byType(MobileQueueItemCard), findsNWidgets(2));
    expect(find.text('Dolomites Dawn (4K HDR)'), findsOneWidget);
    expect(find.text('Ambient Synthwave Mix'), findsOneWidget);
    expect(find.text('#1 · High priority'), findsOneWidget);
    expect(find.text('#2 · Normal'), findsOneWidget);
    expect(find.text('1.42 GB'), findsOneWidget);
    expect(find.text('94 MB'), findsOneWidget);
    expect(find.text('MKV · 2160p · Waiting'), findsOneWidget);
    expect(find.text('MP3 · 320 kbps · Waiting'), findsOneWidget);
    expect(find.text('Remove'), findsNWidgets(2));
    expect(find.byTooltip('Move up'), findsNWidgets(2));
    expect(find.byTooltip('Move down'), findsNWidgets(2));
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(BottomNavigationBar), findsNothing);

    for (final finder in [
      find.byTooltip('Back to Downloads'),
      find.byTooltip('Move up').first,
      find.byTooltip('Move down').first,
      find.widgetWithText(TextButton, 'Remove').first,
    ]) {
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('reorders items in both directions and respects boundaries', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      const MaterialApp(home: MobileQueueScreen(onBack: _noop)),
    );

    await tester.tap(find.byTooltip('Move up').at(0));
    await tester.pumpAndSettle();
    expect(find.text('#1 · High priority'), findsOneWidget);
    expect(find.text('#2 · Normal'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Dolomites Dawn (4K HDR)')).dy,
      lessThan(tester.getTopLeft(find.text('Ambient Synthwave Mix')).dy),
    );

    await tester.tap(find.byTooltip('Move down').at(0));
    await tester.pumpAndSettle();
    expect(find.text('#1 · Normal'), findsOneWidget);
    expect(find.text('#2 · High priority'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Ambient Synthwave Mix')).dy,
      lessThan(tester.getTopLeft(find.text('Dolomites Dawn (4K HDR)')).dy),
    );
    expect(
      find.textContaining('Moved Dolomites Dawn (4K HDR) to #2'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Move up').at(1));
    await tester.pumpAndSettle();
    expect(find.text('#1 · High priority'), findsOneWidget);
    expect(find.text('#2 · Normal'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Dolomites Dawn (4K HDR)')).dy,
      lessThan(tester.getTopLeft(find.text('Ambient Synthwave Mix')).dy),
    );

    await tester.tap(find.byTooltip('Move down').at(1));
    await tester.pumpAndSettle();
    expect(find.text('#1 · High priority'), findsOneWidget);
    expect(find.text('#2 · Normal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removes items from the queue and shows the empty state', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      const MaterialApp(home: MobileQueueScreen(onBack: _noop)),
    );

    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Dolomites Dawn (4K HDR)'), findsNothing);
    expect(find.text('Ambient Synthwave Mix'), findsOneWidget);
    expect(find.text('#1 · Normal'), findsOneWidget);
    expect(
      find.textContaining('no downloaded file was deleted'),
      findsOneWidget,
    );

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Ambient Synthwave Mix'), findsNothing);
    expect(find.byType(MobileQueueItemCard), findsNothing);
    expect(find.text('Your queue is empty'), findsOneWidget);
    expect(find.text('Max 2 active'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Downloads'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back button and system back invoke the back callback', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    var backCount = 0;
    await tester.pumpWidget(
      MaterialApp(home: MobileQueueScreen(onBack: () => backCount++)),
    );

    await tester.tap(find.byTooltip('Back to Downloads'));
    await tester.pumpAndSettle();
    expect(backCount, 1);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(backCount, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty state action returns to Downloads', (tester) async {
    setViewport(tester, const Size(390, 884));
    var backCount = 0;
    await tester.pumpWidget(
      MaterialApp(home: MobileQueueScreen(onBack: () => backCount++)),
    );
    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Downloads'));
    await tester.pumpAndSettle();
    expect(backCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light and dark themes fit 320, 360, 390, and 430 widths', (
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
            home: const MobileQueueScreen(onBack: _noop),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(Scaffold))).brightness,
          theme.brightness,
        );
        expect(find.text('Dolomites Dawn (4K HDR)'), findsOneWidget);
        expect(find.text('Ambient Synthwave Mix'), findsOneWidget);
        expect(
          tester.takeException(),
          isNull,
          reason: 'width $width ${theme.brightness}',
        );
      }
    }
  });

  testWidgets('Mobile Downloads opens Mobile Queue and back returns', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Downloads').last);
    await tester.pumpAndSettle();
    expect(find.byType(MobileDownloadsScreen), findsOneWidget);
    expect(find.text('Queue (2)'), findsOneWidget);

    await tester.tap(find.text('Queue (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileQueueScreen), findsOneWidget);
    expect(find.text('Max 2 active'), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K HDR)'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to Downloads'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileDownloadsScreen), findsOneWidget);
    expect(find.byType(MobileQueueScreen), findsNothing);
    expect(find.text('Downloads'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Desktop Queue remains unchanged above the mobile breakpoint', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 1024));
    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Queue').first);
    await tester.pumpAndSettle();

    expect(find.byType(QueueScreen), findsOneWidget);
    expect(find.byType(MobileQueueScreen), findsNothing);
    expect(
      find.text(
        '3 pending items · 4.12 GB estimated · Max 2 concurrent downloads',
      ),
      findsOneWidget,
    );
    expect(find.text('Dolomites Dawn (4K)'), findsOneWidget);
    expect(find.text('Blender 4.3 Geometry Nodes'), findsOneWidget);
    expect(find.text('Rust Async Internals'), findsOneWidget);
    expect(find.text('Clear queue'), findsOneWidget);
    expect(find.text('Start all'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
