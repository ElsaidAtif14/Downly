import 'package:downly/app/app_theme.dart';
import 'package:downly/features/dashboard/mobile_home_screen.dart';
import 'package:downly/features/dashboard/widgets/dashboard_sidebar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  void setPhoneViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('mobile Home renders the sample content and disabled action', (
    tester,
  ) async {
    setPhoneViewport(tester, const Size(390, 884));
    await tester.pumpWidget(const MaterialApp(home: MobileHomeScreen()));

    expect(find.text('Downly'), findsOneWidget);
    expect(find.text('What would you like to download?'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(find.text('Flutter 3.24 Impeller Deep Dive'), findsOneWidget);
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K)'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Downloads'), findsOneWidget);
    expect(find.text('History'), findsNWidgets(2));
    expect(find.text('Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'URL validation, sample action, clear, and mobile nav are honest',
    (tester) async {
      setPhoneViewport(tester, const Size(390, 884));
      await tester.pumpWidget(const MaterialApp(home: MobileHomeScreen()));

      await tester.enterText(find.byType(TextField), 'not a link');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      await tester.tap(find.text('Analyze URL'));
      await tester.pump();
      expect(find.text('Enter a valid http or https link.'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'https://example.com/video',
      );
      await tester.tap(find.text('Analyze URL'));
      await tester.pump();
      expect(
        find.text('URL analysis is not connected. Nothing was analyzed.'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Clear URL'));
      await tester.pump();
      expect(find.text('https://example.com/video'), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );

      await tester.tap(find.text('Downloads').last);
      await tester.pump();
      expect(
        find.text('Mobile Downloads is not implemented yet.'),
        findsOneWidget,
      );
      expect(find.text('What would you like to download?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('mobile layout works in both V1 themes at narrow widths', (
    tester,
  ) async {
    for (final width in [320.0, 390.0, 430.0]) {
      for (final theme in [DownlyTheme.light, DownlyTheme.dark]) {
        setPhoneViewport(tester, Size(width, 884));
        await tester.pumpWidget(
          MaterialApp(
            theme: DownlyTheme.light,
            darkTheme: DownlyTheme.dark,
            themeMode: theme.brightness == Brightness.light
                ? ThemeMode.light
                : ThemeMode.dark,
            home: const MobileHomeScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(Scaffold))).brightness,
          theme.brightness,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('app selects mobile Home only below desktop width', (
    tester,
  ) async {
    setPhoneViewport(tester, const Size(390, 884));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    expect(find.byType(MobileHomeScreen), findsOneWidget);
    expect(find.byType(DashboardSidebar), findsNothing);

    tester.view.physicalSize = const Size(1280, 1024);
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    expect(find.byType(MobileHomeScreen), findsNothing);
    expect(find.byType(DashboardSidebar), findsOneWidget);
    expect(find.text('Ready to download'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
