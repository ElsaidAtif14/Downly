import 'package:downly/app/app_theme.dart';
import 'package:downly/features/dashboard/mobile_home_screen.dart';
import 'package:downly/features/empty_error_states/mobile_empty_error_states_screen.dart';
import 'package:downly/features/empty_error_states/widgets/mobile_empty_downloads_state.dart';
import 'package:downly/features/empty_error_states/widgets/mobile_invalid_url_state.dart';
import 'package:downly/features/empty_error_states/widgets/mobile_no_internet_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('renders the header and all three Stitch states', (tester) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileEmptyErrorStatesScreen(onBack: _noop, onAddDownload: _noop),
      ),
    );

    expect(find.text('Empty & error states'), findsOneWidget);
    expect(find.byTooltip('Back to Home'), findsOneWidget);
    expect(find.byType(MobileEmptyDownloadsState), findsOneWidget);
    expect(find.text('No active downloads'), findsOneWidget);
    expect(
      find.text(
        'Paste a video or playlist link on Home to start saving media offline.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Add download'), findsOneWidget);
    expect(find.byIcon(Icons.download_done), findsOneWidget);

    expect(find.byType(MobileInvalidUrlState), findsOneWidget);
    expect(find.text('Invalid or unsupported URL'), findsOneWidget);
    expect(
      find.text(
        'Check that the link starts with https:// and points to a supported '
        'media page.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.link_off), findsOneWidget);

    expect(find.byType(MobileNoInternetState), findsOneWidget);
    expect(find.text('No internet connection'), findsOneWidget);
    expect(
      find.text(
        'Active downloads are paused and will resume automatically when '
        'online.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry connection'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);

    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.text('Pause'), findsNothing);
    expect(find.text('Start all'), findsNothing);

    final emptyTop = tester.getTopLeft(find.byType(MobileEmptyDownloadsState));
    final invalidTop = tester.getTopLeft(find.byType(MobileInvalidUrlState));
    final offlineTop = tester.getTopLeft(find.byType(MobileNoInternetState));
    expect(emptyTop.dy, lessThan(invalidTop.dy));
    expect(invalidTop.dy, lessThan(offlineTop.dy));

    for (final finder in [
      find.byTooltip('Back to Home'),
      find.widgetWithText(FilledButton, 'Add download'),
      find.ancestor(
        of: find.text('Retry connection'),
        matching: find.byType(InkWell),
      ),
    ]) {
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('back and Add download navigate back to Mobile Home', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigatorKey, home: const MobileHomeScreen()),
    );

    void openStates() {
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (context) => MobileEmptyErrorStatesScreen(
            onBack: () => Navigator.of(context).pop(),
            onAddDownload: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }

    openStates();
    await tester.pumpAndSettle();
    expect(find.byType(MobileEmptyErrorStatesScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileEmptyErrorStatesScreen), findsNothing);
    expect(find.text('What would you like to download?'), findsOneWidget);

    openStates();
    await tester.pumpAndSettle();
    expect(find.byType(MobileEmptyErrorStatesScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Add download'));
    await tester.pumpAndSettle();
    expect(find.byType(MobileEmptyErrorStatesScreen), findsNothing);
    expect(find.text('What would you like to download?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('system back invokes the back callback', (tester) async {
    setViewport(tester, const Size(390, 884));
    var backCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MobileEmptyErrorStatesScreen(
          onBack: () => backCount++,
          onAddDownload: _noop,
        ),
      ),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(backCount, 1);
    expect(find.byType(MobileEmptyErrorStatesScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('retry connection shows honest sample feedback', (tester) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(
      MaterialApp(
        home: MobileEmptyErrorStatesScreen(onBack: _noop, onAddDownload: _noop),
      ),
    );

    await tester.tap(find.text('Retry connection'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Connection retry is not connected. No network request was made.',
      ),
      findsOneWidget,
    );
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.byType(MobileEmptyErrorStatesScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light and dark layouts fit 320, 360, 390, and 430 widths', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        setViewport(tester, Size(width, 884));
        await tester.pumpWidget(
          MaterialApp(
            theme: DownlyTheme.light,
            darkTheme: DownlyTheme.dark,
            themeMode: mode,
            home: MobileEmptyErrorStatesScreen(
              onBack: _noop,
              onAddDownload: _noop,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(Scaffold))).brightness,
          mode == ThemeMode.light ? Brightness.light : Brightness.dark,
        );
        expect(find.text('Empty & error states'), findsOneWidget);
        expect(find.text('No active downloads'), findsOneWidget);
        expect(find.text('Invalid or unsupported URL'), findsOneWidget);
        expect(find.text('No internet connection'), findsOneWidget);
        expect(find.text('Retry connection'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'width $width $mode');
      }
    }
  });
}

void _noop() {}
