import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/di/injection_container.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/dashboard/mobile_home_screen.dart';
import '../features/downloads/downloads_screen.dart';
import '../features/downloads/mobile_downloads_screen.dart';
import '../features/empty_error_states/mobile_empty_error_states_screen.dart';
import '../features/history/history_screen.dart';
import '../features/history/mobile_history_screen.dart';
import '../features/media_details/media_details_screen.dart';
import '../features/media_details/mobile_media_details_screen.dart';
import '../features/onboarding/data/onboarding_store.dart';
import '../features/onboarding/startup_gate.dart';
import '../features/playlists/playlists_screen.dart';
import '../features/queue/mobile_queue_screen.dart';
import '../features/queue/queue_sample_data.dart';
import '../features/queue/queue_screen.dart';
import '../features/settings/data/theme_mode_store.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/mobile_settings_screen.dart';
import 'app_theme.dart';

class DownlyApp extends StatefulWidget {
  const DownlyApp({
    super.key,
    this.onboardingStore,
    this.themeModeStore,
    this.splashDuration = const Duration(milliseconds: 900),
    this.storageTimeout = const Duration(seconds: 2),
  });

  /// Optional storage overrides for tests; production resolves from DI.
  final OnboardingStore? onboardingStore;
  final ThemeModeStore? themeModeStore;
  final Duration splashDuration;
  final Duration storageTimeout;

  /// Named route for the standalone mobile Empty & Error States gallery.
  static const emptyErrorStatesRoute = '/mobile/empty-error-states';

  @override
  State<DownlyApp> createState() => _DownlyAppState();
}

class _DownlyAppState extends State<DownlyApp> {
  static const _mobileBreakpoint = 600.0;
  static const _mobileScreenOrder = [
    _AppScreen.dashboard,
    _AppScreen.mobileMediaDetails,
    _AppScreen.mobileDownloads,
    _AppScreen.mobileQueue,
    _AppScreen.mobileHistory,
    _AppScreen.mobileSettings,
  ];

  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  late final OnboardingStore _onboardingStore;
  late final ThemeModeStore _themeModeStore;
  late ThemeMode _themeMode;
  _AppScreen _screen = _AppScreen.dashboard;
  String? _mobileSourceUrl;
  final Set<_AppScreen> _visitedMobileScreens = {_AppScreen.dashboard};
  final List<_AppScreen> _mobileReturnStack = [];

  @override
  void initState() {
    super.initState();
    _onboardingStore = widget.onboardingStore ?? getIt<OnboardingStore>();
    _themeModeStore = widget.themeModeStore ?? getIt<ThemeModeStore>();
    _themeMode = _themeModeStore.themeMode;
  }

  void _toggleTheme() {
    _setThemeMode(
      _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  void _setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    setState(() => _themeMode = mode);
    unawaited(_themeModeStore.setThemeMode(mode));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Downly',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      theme: DownlyTheme.light,
      darkTheme: DownlyTheme.dark,
      themeMode: _themeMode,
      home: LayoutBuilder(
        builder: (context, constraints) {
          final useMobileShell = _useMobileShell(context, constraints);
          final shell = useMobileShell
              ? _buildMobileShell()
              : _buildDesktopScreen();
          return StartupGate(
            enabled: _usesStartupGate(useMobileShell),
            store: _onboardingStore,
            splashDuration: widget.splashDuration,
            storageTimeout: widget.storageTimeout,
            child: shell,
          );
        },
      ),
      onGenerateRoute: _generateRoute,
    );
  }

  bool _useMobileShell(BuildContext context, BoxConstraints constraints) {
    final isAndroidPhone =
        defaultTargetPlatform == TargetPlatform.android &&
        MediaQuery.sizeOf(context).shortestSide < _mobileBreakpoint;
    return isAndroidPhone || constraints.maxWidth < _mobileBreakpoint;
  }

  bool _usesStartupGate(bool useMobileShell) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return useMobileShell;
    }
    return defaultTargetPlatform == TargetPlatform.linux && !useMobileShell;
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    if (settings.name != DownlyApp.emptyErrorStatesRoute) return null;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (routeContext) => MobileEmptyErrorStatesScreen(
        onBack: () {
          final navigator = Navigator.of(routeContext);
          if (navigator.canPop()) {
            navigator.pop();
          } else {
            _switchMobileTab(_AppScreen.dashboard);
          }
        },
        onAddDownload: () {
          final navigator = Navigator.of(routeContext);
          if (navigator.canPop()) {
            navigator.pop();
          }
          _switchMobileTab(_AppScreen.dashboard);
        },
      ),
    );
  }

  Widget _buildMobileShell() {
    final current = _mobileScreenFor(_screen);
    final screens = _mobileScreenOrder
        .where(
          (screen) =>
              _visitedMobileScreens.contains(screen) || screen == current,
        )
        .toList();
    final activeIndex = screens.indexOf(current);
    return IndexedStack(
      index: activeIndex,
      sizing: StackFit.expand,
      children: [
        for (final screen in screens)
          KeyedSubtree(
            key: ValueKey(screen),
            child: _buildMobileScreen(screen, isActive: screen == current),
          ),
      ],
    );
  }

  Widget _buildMobileScreen(_AppScreen screen, {required bool isActive}) {
    return switch (screen) {
      _AppScreen.dashboard => MobileHomeScreen(
        onOpenDownloads: () => _switchMobileTab(_AppScreen.mobileDownloads),
        onOpenHistory: () => _switchMobileTab(_AppScreen.mobileHistory),
        onOpenSettings: () => _switchMobileTab(_AppScreen.mobileSettings),
        onAnalyzeUrl: (url) {
          _mobileSourceUrl = url;
          _pushMobileScreen(_AppScreen.mobileMediaDetails);
        },
      ),
      _AppScreen.mobileMediaDetails => MobileMediaDetailsScreen(
        sourceUrl: _mobileSourceUrl,
        onBack: _mobileBack,
        handleSystemBack: isActive,
      ),
      _AppScreen.mobileDownloads => MobileDownloadsScreen(
        onOpenHome: () => _switchMobileTab(_AppScreen.dashboard),
        onBack: _mobileBack,
        onOpenQueue: () => _pushMobileScreen(_AppScreen.mobileQueue),
        queueCount: QueueSampleData.mobileItems.length,
        onOpenHistory: () => _switchMobileTab(_AppScreen.mobileHistory),
        onOpenSettings: () => _switchMobileTab(_AppScreen.mobileSettings),
        handleSystemBack: isActive,
      ),
      _AppScreen.mobileQueue => MobileQueueScreen(
        onBack: _mobileBack,
        handleSystemBack: isActive,
      ),
      _AppScreen.mobileHistory => MobileHistoryScreen(
        onOpenHome: () => _switchMobileTab(_AppScreen.dashboard),
        onOpenDownloads: () => _switchMobileTab(_AppScreen.mobileDownloads),
        onOpenSettings: () => _switchMobileTab(_AppScreen.mobileSettings),
        onBack: _mobileBack,
        handleSystemBack: isActive,
      ),
      _AppScreen.mobileSettings => MobileSettingsScreen(
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
        onOpenHome: () => _switchMobileTab(_AppScreen.dashboard),
        onOpenDownloads: () => _switchMobileTab(_AppScreen.mobileDownloads),
        onOpenHistory: () => _switchMobileTab(_AppScreen.mobileHistory),
        onBack: _mobileBack,
        handleSystemBack: isActive,
      ),
      _ => _buildMobileScreen(_AppScreen.dashboard, isActive: isActive),
    };
  }

  Widget _buildDesktopScreen() {
    final screen = _desktopScreenFor(_screen);
    return switch (screen) {
      _AppScreen.mediaDetails => MediaDetailsScreen(
        onBack: () => _showScreen(_AppScreen.dashboard),
        onOpenDownloads: () => _showScreen(_AppScreen.downloads),
        onOpenQueue: () => _showScreen(_AppScreen.queue),
        onOpenHistory: () => _showScreen(_AppScreen.history),
        onOpenPlaylists: () => _showScreen(_AppScreen.playlists),
        onOpenSettings: () => _showScreen(_AppScreen.settings),
        onThemeToggle: _toggleTheme,
      ),
      _AppScreen.downloads => DownloadsScreen(
        onOpenHome: () => _showScreen(_AppScreen.dashboard),
        onOpenQueue: () => _showScreen(_AppScreen.queue),
        onOpenHistory: () => _showScreen(_AppScreen.history),
        onOpenPlaylists: () => _showScreen(_AppScreen.playlists),
        onOpenSettings: () => _showScreen(_AppScreen.settings),
        onThemeToggle: _toggleTheme,
      ),
      _AppScreen.queue => QueueScreen(
        onOpenHome: () => _showScreen(_AppScreen.dashboard),
        onOpenDownloads: () => _showScreen(_AppScreen.downloads),
        onOpenHistory: () => _showScreen(_AppScreen.history),
        onOpenPlaylists: () => _showScreen(_AppScreen.playlists),
        onOpenSettings: () => _showScreen(_AppScreen.settings),
        onThemeToggle: _toggleTheme,
      ),
      _AppScreen.history => HistoryScreen(
        onOpenHome: () => _showScreen(_AppScreen.dashboard),
        onOpenDownloads: () => _showScreen(_AppScreen.downloads),
        onOpenQueue: () => _showScreen(_AppScreen.queue),
        onOpenPlaylists: () => _showScreen(_AppScreen.playlists),
        onOpenSettings: () => _showScreen(_AppScreen.settings),
        onThemeToggle: _toggleTheme,
      ),
      _AppScreen.playlists => PlaylistsScreen(
        onOpenHome: () => _showScreen(_AppScreen.dashboard),
        onOpenDownloads: () => _showScreen(_AppScreen.downloads),
        onOpenQueue: () => _showScreen(_AppScreen.queue),
        onOpenHistory: () => _showScreen(_AppScreen.history),
        onOpenSettings: () => _showScreen(_AppScreen.settings),
        onThemeToggle: _toggleTheme,
      ),
      _AppScreen.settings => SettingsScreen(
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
        onThemeToggle: _toggleTheme,
        onOpenHome: () => _showScreen(_AppScreen.dashboard),
        onOpenDownloads: () => _showScreen(_AppScreen.downloads),
        onOpenQueue: () => _showScreen(_AppScreen.queue),
        onOpenPlaylists: () => _showScreen(_AppScreen.playlists),
        onOpenHistory: () => _showScreen(_AppScreen.history),
      ),
      _ => DashboardScreen(
        onThemeToggle: _toggleTheme,
        onOpenSampleDetails: () => _showScreen(_AppScreen.mediaDetails),
        onOpenDownloads: () => _showScreen(_AppScreen.downloads),
        onOpenQueue: () => _showScreen(_AppScreen.queue),
        onOpenHistory: () => _showScreen(_AppScreen.history),
        onOpenPlaylists: () => _showScreen(_AppScreen.playlists),
        onOpenSettings: () => _showScreen(_AppScreen.settings),
      ),
    };
  }

  _AppScreen _mobileScreenFor(_AppScreen screen) => switch (screen) {
    _AppScreen.dashboard => _AppScreen.dashboard,
    _AppScreen.mobileMediaDetails ||
    _AppScreen.mediaDetails => _AppScreen.mobileMediaDetails,
    _AppScreen.mobileDownloads ||
    _AppScreen.downloads => _AppScreen.mobileDownloads,
    _AppScreen.mobileQueue || _AppScreen.queue => _AppScreen.mobileQueue,
    _AppScreen.mobileHistory || _AppScreen.history => _AppScreen.mobileHistory,
    _AppScreen.mobileSettings ||
    _AppScreen.settings => _AppScreen.mobileSettings,
    // No dedicated mobile Playlists design is approved; Home is the safe
    // mobile fallback at phone widths.
    _AppScreen.playlists => _AppScreen.dashboard,
  };

  _AppScreen _desktopScreenFor(_AppScreen screen) => switch (screen) {
    _AppScreen.mobileMediaDetails => _AppScreen.mediaDetails,
    _AppScreen.mobileDownloads => _AppScreen.downloads,
    _AppScreen.mobileQueue => _AppScreen.queue,
    _AppScreen.mobileHistory => _AppScreen.history,
    _AppScreen.mobileSettings => _AppScreen.settings,
    _ => screen,
  };

  void _prepareNavigation() {
    FocusManager.instance.primaryFocus?.unfocus();
    _scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
  }

  void _showScreen(_AppScreen screen) {
    _prepareNavigation();
    setState(() {
      _mobileReturnStack.clear();
      _screen = screen;
    });
  }

  void _switchMobileTab(_AppScreen tab) {
    final current = _mobileScreenFor(_screen);
    if (current == tab) {
      if (_mobileReturnStack.isNotEmpty) {
        setState(_mobileReturnStack.clear);
      }
      return;
    }
    _prepareNavigation();
    setState(() {
      _visitedMobileScreens.add(current);
      _visitedMobileScreens.add(tab);
      _mobileReturnStack.clear();
      _screen = tab;
    });
  }

  void _pushMobileScreen(_AppScreen screen) {
    final current = _mobileScreenFor(_screen);
    if (current == screen) return;
    _prepareNavigation();
    setState(() {
      _visitedMobileScreens.add(current);
      _visitedMobileScreens.add(screen);
      _mobileReturnStack.add(current);
      _screen = screen;
    });
  }

  void _mobileBack() {
    final current = _mobileScreenFor(_screen);
    final target = _mobileReturnStack.isNotEmpty
        ? _mobileReturnStack.last
        : (current == _AppScreen.dashboard ? null : _AppScreen.dashboard);
    if (target == null) return;
    _prepareNavigation();
    setState(() {
      _visitedMobileScreens.add(current);
      _visitedMobileScreens.add(target);
      if (_mobileReturnStack.isNotEmpty) {
        _mobileReturnStack.removeLast();
      }
      _screen = target;
    });
  }
}

enum _AppScreen {
  dashboard,
  mobileMediaDetails,
  mobileDownloads,
  mobileQueue,
  mobileHistory,
  mobileSettings,
  mediaDetails,
  downloads,
  queue,
  history,
  playlists,
  settings,
}
