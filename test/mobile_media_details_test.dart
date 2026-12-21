import 'package:downly/app/app_theme.dart';
import 'package:downly/features/media_details/media_details_sample_data.dart';
import 'package:downly/features/media_details/mobile_media_details_screen.dart';
import 'package:downly/features/media_details/widgets/mobile_media_details_action_bar.dart';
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

  testWidgets('mobile Media Details uses the approved compact hierarchy', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 1000));
    await tester.pumpWidget(
      const MaterialApp(home: MobileMediaDetailsScreen(onBack: _noop)),
    );

    expect(find.text('Media details'), findsOneWidget);
    expect(find.text(MediaDetailsSampleData.title), findsOneWidget);
    expect(find.text('Quality preset'), findsOneWidget);
    expect(find.text('Best 4K'), findsOneWidget);
    expect(find.text('1080p HD'), findsOneWidget);
    expect(find.text('Audio Only'), findsOneWidget);
    expect(find.text('Video format & codec'), findsOneWidget);
    expect(find.text('Audio track'), findsOneWidget);
    expect(find.text('Subtitles'), findsOneWidget);
    expect(find.text('Save destination'), findsOneWidget);
    expect(find.text('Advanced settings'), findsOneWidget);
    expect(find.text('Filename template'), findsNothing);
    expect(find.text('Resolution'), findsNothing);
    expect(
      find.text('Sample media details · source URL not analyzed'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('quality, format, audio, and subtitle controls update locally', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 1000));
    await tester.pumpWidget(
      const MaterialApp(home: MobileMediaDetailsScreen(onBack: _noop)),
    );

    await tester.tap(find.text('1080p HD'));
    await tester.pump();
    expect(find.text('MP4 · H.264 · 30fps'), findsOneWidget);
    expect(find.text('Download 1080p MP4'), findsOneWidget);

    await tester.tap(find.text('Video format & codec'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WebM · VP9 · 60fps'));
    await tester.pumpAndSettle();
    expect(find.text('WebM · VP9 · 60fps'), findsOneWidget);

    await tester.tap(find.text('Audio track'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English · AAC 256 kbps'));
    await tester.pumpAndSettle();
    expect(find.text('English · AAC 256 kbps'), findsOneWidget);

    await tester.tap(find.text('Subtitles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No subtitles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply sample selection'));
    await tester.pumpAndSettle();
    expect(find.text('None'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('download and destination feedback do not claim real work', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 1000));
    await tester.pumpWidget(
      const MaterialApp(home: MobileMediaDetailsScreen(onBack: _noop)),
    );

    await tester.tap(find.text('Save destination'));
    await tester.pump();
    expect(
      find.text(
        'Folder selection is not connected. The displayed path is sample data.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Download 4K MKV'));
    await tester.pump();
    expect(
      find.text('Downloads are not connected. No file was downloaded.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading, unavailable, and error states are shown', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 1000));
    for (final state in [
      MediaDetailsState.loading,
      MediaDetailsState.unavailable,
      MediaDetailsState.error,
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: MobileMediaDetailsScreen(onBack: _noop, state: state),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(MobileMediaDetailsActionBar), findsNothing);
      switch (state) {
        case MediaDetailsState.loading:
          expect(find.text('Loading media details'), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
        case MediaDetailsState.unavailable:
          expect(find.text('Media unavailable'), findsOneWidget);
        case MediaDetailsState.error:
          expect(find.text('Could not show media details'), findsOneWidget);
        case MediaDetailsState.ready:
          fail('The ready state is not part of this test.');
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('missing thumbnail displays an accessible fallback', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 1000));
    await tester.pumpWidget(
      const MaterialApp(
        home: MobileMediaDetailsScreen(
          onBack: _noop,
          thumbnailAsset: 'assets/images/not-present.jpg',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Preview unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile layout fits widths and both V1 themes', (tester) async {
    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        setViewport(tester, Size(width, 1000));
        await tester.pumpWidget(
          MaterialApp(
            theme: DownlyTheme.light,
            darkTheme: DownlyTheme.dark,
            themeMode: mode,
            home: const MobileMediaDetailsScreen(onBack: _noop),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(Scaffold))).brightness,
          mode == ThemeMode.light ? Brightness.light : Brightness.dark,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('valid Mobile Home URL opens the labeled sample details screen', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 884));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://example.com/media');
    await tester.pump();
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();

    expect(find.byType(MobileMediaDetailsScreen), findsOneWidget);
    expect(find.text('Media details'), findsOneWidget);
    expect(
      find.text('Sample media details · source URL not analyzed'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.text('What would you like to download?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
