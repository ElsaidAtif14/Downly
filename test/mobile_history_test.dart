import 'package:downly/app/app_theme.dart';
import 'package:downly/features/history/history_screen.dart';
import 'package:downly/features/history/mobile_history_screen.dart';
import 'package:downly/features/history/widgets/history_sidebar.dart';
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

  testWidgets('renders mobile history records, groups, and status badges', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileHistoryScreen(onOpenHome: () {}, onOpenDownloads: () {}),
      ),
    );
    expect(find.text('126 saved'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K)'), findsOneWidget);
    expect(find.text('Flutter Shader Workshop'), findsOneWidget);
    expect(find.text('Completed'), findsNWidgets(3));
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.textContaining('Sample history only'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search, media, date, and status filters combine', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileHistoryScreen(onOpenHome: () {}, onOpenDownloads: () {}),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Lofi');
    await tester.pumpAndSettle();
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
    await tester.tap(find.text('Video'));
    await tester.pumpAndSettle();
    expect(find.text('Lofi Beats Coding'), findsNothing);
    await tester.tap(find.byTooltip('Filter history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All time'));
    await tester.tap(find.text('Failed'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('No matching history'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
  });

  testWidgets('date and status filters select matching samples', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileHistoryScreen(onOpenHome: () {}, onOpenDownloads: () {}),
      ),
    );
    await tester.tap(find.byTooltip('Filter history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 days'));
    await tester.tap(find.text('Cancelled').last);
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('Blender 4.3 Geometry Nodes'), findsOneWidget);
    expect(find.text('Lofi Beats Coding'), findsNothing);
  });

  testWidgets('all media chips and date ranges are selectable', (tester) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileHistoryScreen(onOpenHome: () {}, onOpenDownloads: () {}),
      ),
    );
    await tester.tap(find.text('Audio'));
    await tester.pumpAndSettle();
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K)'), findsNothing);
    await tester.ensureVisible(find.text('Playlists'));
    await tester.tap(find.text('Playlists'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter Shader Workshop'), findsOneWidget);
    expect(find.text('Lofi Beats Coding'), findsNothing);
    await tester.ensureVisible(find.text('All').first);
    await tester.tap(find.text('All').first);
    await tester.tap(find.byTooltip('Filter history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(find.text('Dolomites Dawn (4K)'), findsOneWidget);
    await tester.tap(find.byTooltip('Filter history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All time'));
    await tester.tap(find.text('Show results'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('selection, opening, and retry actions remain local', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileHistoryScreen(onOpenHome: () {}, onOpenDownloads: () {}),
      ),
    );
    await tester.tap(find.text('Lofi Beats Coding'));
    await tester.tap(find.byTooltip('Open sample item').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Selected sample item. No local file was opened.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byTooltip('Retry sample'));
    await tester.tap(find.byTooltip('Retry sample'));
    await tester.pumpAndSettle();
    expect(
      find.text('Retry is a sample action. No download was started.'),
      findsOneWidget,
    );
  });

  testWidgets('clear history is confirmed before sample records are cleared', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileHistoryScreen(onOpenHome: () {}, onOpenDownloads: () {}),
      ),
    );
    await tester.tap(find.byTooltip('History actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history').last);
    await tester.pumpAndSettle();
    expect(find.text('Clear history?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('126 saved'), findsOneWidget);
    await tester.tap(find.byTooltip('History actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history').last);
    await tester.pumpAndSettle();
    expect(find.text('0 saved'), findsOneWidget);
    expect(find.text('No history yet'), findsOneWidget);
  });

  testWidgets('filtered empty state can be cleared', (tester) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileHistoryScreen(onOpenHome: () {}, onOpenDownloads: () {}),
      ),
    );
    await tester.enterText(find.byType(TextField), 'no matches');
    await tester.pumpAndSettle();
    expect(find.text('No matching history'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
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
            home: MobileHistoryScreen(
              onOpenHome: () {},
              onOpenDownloads: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '$width ${theme.brightness}',
        );
      }
    }
  });

  testWidgets(
    'mobile navigation opens Mobile History and desktop History remains',
    (tester) async {
      setViewport(tester, const Size(390, 884));
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('History').last);
      await tester.pumpAndSettle();
      expect(find.byType(MobileHistoryScreen), findsOneWidget);
      expect(find.byType(HistoryScreen), findsNothing);

      tester.view.physicalSize = const Size(1280, 1024);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();
      expect(find.byType(HistoryScreen), findsOneWidget);
      expect(find.byType(HistorySidebar), findsOneWidget);
      expect(find.byType(MobileHistoryScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
