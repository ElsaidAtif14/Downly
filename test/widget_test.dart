import 'package:downly/features/downloads/downloads_sample_data.dart';
import 'package:downly/features/downloads/downloads_screen.dart';
import 'package:downly/features/history/history_screen.dart';
import 'package:downly/features/media_details/media_details_sample_data.dart';
import 'package:downly/features/media_details/media_details_screen.dart';
import 'package:downly/features/queue/queue_sample_data.dart';
import 'package:downly/features/queue/queue_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('desktop dashboard renders its approved sections', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());

    expect(find.text('Ready to download'), findsOneWidget);
    expect(find.text('Active downloads'), findsNWidgets(2));
    expect(find.text('Recent activity'), findsOneWidget);
    expect(find.text('Flutter 3.24 Impeller Deep Dive'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appearance control switches between V1 themes', (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.byIcon(Icons.light_mode), findsOneWidget);

    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );
  });

  testWidgets('sample analysis opens details and controls stay local', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();

    expect(find.text('Media details'), findsOneWidget);
    expect(find.text('12 formats available · sample'), findsOneWidget);
    expect(find.text('Download 4K MKV'), findsOneWidget);

    await tester.tap(find.text('1080p'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Downloads'));
    await tester.pumpAndSettle();
    expect(find.text('All (6)'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to download'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details screen shows unavailable and error states', (
    tester,
  ) async {
    Future<void> showState(MediaDetailsState state) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaDetailsScreen(
            onBack: () {},
            onOpenDownloads: () {},
            onOpenQueue: () {},
            onOpenHistory: () {},
            onOpenPlaylists: () {},
            onOpenSettings: () {},
            onThemeToggle: () {},
            state: state,
          ),
        ),
      );
      await tester.pump();
    }

    await showState(MediaDetailsState.unavailable);
    expect(find.text('Media unavailable'), findsOneWidget);

    await showState(MediaDetailsState.error);
    expect(find.text('Could not show media details'), findsOneWidget);

    await showState(MediaDetailsState.loading);
    expect(find.text('Loading media details'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Downloads navigation opens filters and sample actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Downloads').first);
    await tester.pumpAndSettle();

    expect(
      find.text('2 active · 1 paused · 1 waiting · 1 completed · 1 failed'),
      findsOneWidget,
    );
    expect(find.text('All (6)'), findsOneWidget);
    expect(find.text('Rust Async Internals'), findsOneWidget);

    await tester.tap(find.text('Paused (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Blender Geometry Nodes'), findsOneWidget);
    expect(find.text('Flutter Impeller Deep Dive'), findsNothing);
    await tester.tap(find.byTooltip('Resume'));
    await tester.pumpAndSettle();
    expect(
      find.text('Resume is a sample control. No real download state changed.'),
      findsOneWidget,
    );

    await tester.tap(find.text('All (6)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'not in downloads');
    await tester.pumpAndSettle();
    expect(find.text('No downloads found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Downloads screen renders each sample status', (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: DownloadsScreen(
          onOpenHome: () {},
          onOpenQueue: () {},
          onOpenHistory: () {},
          onOpenPlaylists: () {},
          onOpenSettings: () {},
          onThemeToggle: () {},
        ),
      ),
    );

    for (final label in [
      'Downloading',
      'Paused',
      'Waiting',
      'Completed',
      'Failed',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(DownloadsSampleData.items, hasLength(5));
    expect(find.text('All (6)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Queue navigation supports local item and queue actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Queue').first);
    await tester.pumpAndSettle();

    expect(find.text('Queue'), findsNWidgets(2));
    expect(
      find.text(
        '3 pending items · 4.12 GB estimated · Max 2 concurrent downloads',
      ),
      findsOneWidget,
    );
    expect(find.text('Dolomites Dawn (4K)'), findsOneWidget);
    expect(find.text('Blender 4.3 Geometry Nodes'), findsOneWidget);
    expect(find.text('Rust Async Internals'), findsOneWidget);

    final horizontalTable = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.right,
    );
    await tester.drag(horizontalTable.last, const Offset(-480, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Start now').first);
    await tester.pumpAndSettle();
    expect(find.text('Downloading'), findsOneWidget);
    expect(find.text('18% · sample'), findsOneWidget);

    await tester.tap(find.byTooltip('Pause item').first);
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsNWidgets(2));
    expect(
      find.textContaining('sample only, no real queue changed.'),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<QueueStateView>),
        matching: find.text('Paused'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Queue scheduler is paused'), findsOneWidget);
    await tester.tap(find.text('Resume queue').last);
    await tester.pumpAndSettle();
    expect(find.text('Queue scheduler is paused'), findsNothing);

    await tester.tap(find.text('Empty'));
    await tester.pumpAndSettle();
    expect(find.text('Your download queue is empty'), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Clear queue empties only the sample queue state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: QueueScreen(
          onOpenHome: () {},
          onOpenDownloads: () {},
          onOpenHistory: () {},
          onOpenPlaylists: () {},
          onOpenSettings: () {},
          onThemeToggle: () {},
        ),
      ),
    );
    await tester.tap(find.text('Clear queue'));
    await tester.pumpAndSettle();

    expect(find.text('Your download queue is empty'), findsOneWidget);
    expect(
      find.text('Sample queue cleared · sample only, no real queue changed.'),
      findsOneWidget,
    );
    expect(find.text('Dolomites Dawn (4K)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('History search and status filtering show matching samples', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: HistoryScreen(
          onOpenHome: () {},
          onOpenDownloads: () {},
          onOpenQueue: () {},
          onOpenPlaylists: () {},
          onOpenSettings: () {},
          onThemeToggle: () {},
        ),
      ),
    );

    expect(
      find.text('126 saved entries · 48.2 GB total downloaded'),
      findsOneWidget,
    );
    expect(find.text('Lofi Beats Coding'), findsOneWidget);
    expect(find.text('Rust Async Internals'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'rust');
    await tester.pumpAndSettle();
    expect(find.text('Rust Async Internals'), findsOneWidget);
    expect(find.text('Dolomites Dawn (4K)'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('All statuses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Failed').last);
    await tester.pumpAndSettle();
    expect(find.text('Rust Async Internals'), findsOneWidget);
    expect(find.text('Lofi Beats Coding'), findsNothing);

    await tester.tap(find.text('Audio'));
    await tester.pumpAndSettle();
    expect(find.text('No history entries found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('History clear requires confirmation and clears sample only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: HistoryScreen(
          onOpenHome: () {},
          onOpenDownloads: () {},
          onOpenQueue: () {},
          onOpenPlaylists: () {},
          onOpenSettings: () {},
          onThemeToggle: () {},
        ),
      ),
    );
    await tester.tap(find.text('Clear history').first);
    await tester.pumpAndSettle();
    expect(find.text('Clear history?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Lofi Beats Coding'), findsOneWidget);

    await tester.tap(find.text('Clear history').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history').last);
    await tester.pumpAndSettle();
    expect(find.text('Your history is empty'), findsOneWidget);
    expect(
      find.text('0 saved entries · 0.0 GB total downloaded'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('History navigation connects from all existing screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('History').first);
    await tester.pumpAndSettle();
    expect(
      find.text('126 saved entries · 48.2 GB total downloaded'),
      findsOneWidget,
    );

    await tester.tap(find.text('Queue').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Playlists screen renders sample overview and unavailable media',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.tap(find.text('Playlists'));
      await tester.pumpAndSettle();

      expect(find.text('Playlist videos'), findsOneWidget);
      expect(
        find.text('12 videos  ·  4.86 GB total  ·  4 selected (1.58 GB)'),
        findsOneWidget,
      );
      expect(find.text('Impeller Rendering Pipeline Overview'), findsOneWidget);
      expect(find.text('Internal Benchmark Livestream'), findsOneWidget);
      expect(find.text('Private'), findsNWidgets(2));
      expect(
        find.text(
          'Sample playlist only · analysis and downloads are not connected',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Playlists selection and action feedback stay local', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Playlists'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(find.text('Deselect all'), findsOneWidget);
    await tester.tap(find.text('Deselect all'));
    await tester.pumpAndSettle();
    expect(find.text('Select all'), findsOneWidget);
    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(find.text('Deselect all'), findsOneWidget);

    await tester.tap(find.text('Download selected (11)'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Download selected is a sample control; no download will start.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Playlists navigation connects from every existing sidebar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Playlists'));
    await tester.pumpAndSettle();
    for (final section in [
      'Queue',
      'Playlists',
      'History',
      'Playlists',
      'Downloads',
      'Playlists',
      'Home',
    ]) {
      await tester.tap(find.text(section).first);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Analyze URL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playlists').first);
    await tester.pumpAndSettle();
    expect(find.text('Playlist videos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Settings screen renders all Stitch sections and local controls',
    (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.view.physicalSize = const Size(1280, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      for (final section in [
        'General',
        'Downloads',
        'Audio & Subtitles',
        'Engine',
        'Advanced',
        'About',
      ]) {
        expect(find.text(section).first, findsOneWidget);
      }
      expect(find.text('Default video quality'), findsOneWidget);
      expect(find.text('Temporary files & cache'), findsOneWidget);
      expect(find.text('Not connected in this build'), findsOneWidget);

      final notificationsRow = find
          .ancestor(
            of: find.text('Desktop notifications'),
            matching: find.byType(Row),
          )
          .first;
      final notificationSwitch = find
          .descendant(of: notificationsRow, matching: find.byType(Switch))
          .first;
      expect(tester.widget<Switch>(notificationSwitch).value, isTrue);
      await tester.tap(notificationSwitch);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(notificationSwitch).value, isFalse);

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.light,
      );
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.dark,
      );

      await tester.tap(find.text('System'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SegmentedButton<ThemeMode>>(
              find.byType(SegmentedButton<ThemeMode>),
            )
            .selected,
        {ThemeMode.system},
      );
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.light,
      );

      await tester.tap(find.text('About').first);
      await tester.pumpAndSettle();
      expect(find.text('Downly Desktop v2.4.0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Settings reset confirms and restores local defaults', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reset defaults'));
    await tester.pumpAndSettle();
    expect(find.text('Reset settings?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('1080p Full HD'), findsOneWidget);

    await tester.tap(find.text('Reset defaults'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset defaults').last);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Displayed defaults restored; theme is saved, other settings remain local.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings navigation is connected from each desktop screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    for (final step in [
      'Settings',
      'Queue',
      'Settings',
      'History',
      'Settings',
      'Downloads',
      'Settings',
      'Playlists',
      'Settings',
      'Home',
      'Analyze URL',
      'Settings',
    ]) {
      await tester.tap(find.text(step).first);
      await tester.pumpAndSettle();
    }
    expect(
      find.text(
        'Configure application preferences, download defaults, media engine, and network behavior.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard inline destinations open their connected screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    expect(find.text('not connected'), findsOneWidget);
    expect(
      find.text(
        'Dashboard activity uses sample data. URL analysis and downloads are not connected.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Quick settings'));
    await tester.pumpAndSettle();
    expect(find.text('Application language'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View all downloads'));
    await tester.pumpAndSettle();
    expect(find.text('All (6)'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open history'));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'desktop layouts scroll at minimum width and theme stays synchronized',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp());
      expect(find.text('Ready to download'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('View all downloads'));
      await tester.pumpAndSettle();
      expect(find.text('All (6)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Queue').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('3 pending items'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Playlists'));
      await tester.pumpAndSettle();
      expect(find.text('Playlist videos'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.light,
      );

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.light,
      );
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.dark,
      );

      await tester.tap(find.text('Analyze URL'));
      await tester.pumpAndSettle();
      expect(find.text('Media details'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.dark,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
