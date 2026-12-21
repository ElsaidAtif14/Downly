import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../dashboard/widgets/mobile_bottom_navigation.dart';
import 'settings_sample_data.dart';
import 'widgets/mobile_settings_group.dart';
import 'widgets/mobile_settings_option_row.dart';
import 'widgets/mobile_settings_switch_row.dart';

class MobileSettingsScreen extends StatefulWidget {
  const MobileSettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onOpenHome,
    required this.onOpenDownloads,
    required this.onOpenHistory,
    this.onBack,
    this.handleSystemBack = true,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onOpenHome;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenHistory;
  final VoidCallback? onBack;
  final bool handleSystemBack;

  @override
  State<MobileSettingsScreen> createState() => _MobileSettingsScreenState();
}

class _MobileSettingsScreenState extends State<MobileSettingsScreen> {
  String _language = SettingsSampleData.languages.first;
  String _quality = SettingsSampleData.qualities[1];
  String _concurrency = SettingsSampleData.concurrency[1];
  String _retries = SettingsSampleData.retries.first;
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Settings',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  112,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MobileSettingsGroup(
                      title: 'General',
                      children: [
                        MobileSettingsOptionRow(
                          title: 'Theme',
                          value: _themeLabel(widget.themeMode),
                          leading: const Icon(Icons.dark_mode_outlined),
                          onTap: _chooseTheme,
                        ),
                        MobileSettingsOptionRow(
                          title: 'Language',
                          value: _language,
                          onTap: () => _chooseValue(
                            title: 'Language',
                            options: SettingsSampleData.languages,
                            selected: _language,
                            onSelected: (value) =>
                                setState(() => _language = value),
                          ),
                        ),
                        MobileSettingsSwitchRow(
                          title: 'Notifications',
                          description: 'Progress & completion alerts',
                          value: _notifications,
                          onChanged: (value) =>
                              setState(() => _notifications = value),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    MobileSettingsGroup(
                      title: 'Downloads',
                      children: [
                        MobileSettingsOptionRow(
                          title: 'Default folder',
                          value: SettingsSampleData.downloadDirectory,
                          monoValue: true,
                          leading: const Icon(Icons.folder_open_outlined),
                          onTap: () => _showUnavailable('Folder browsing'),
                        ),
                        MobileSettingsOptionRow(
                          title: 'Default quality',
                          value: _qualityDescription(_quality),
                          onTap: () => _chooseValue(
                            title: 'Default quality',
                            options: SettingsSampleData.qualities,
                            selected: _quality,
                            onSelected: (value) =>
                                setState(() => _quality = value),
                          ),
                        ),
                        MobileSettingsOptionRow(
                          title: 'Concurrent downloads',
                          value: _concurrencyDescription(_concurrency),
                          onTap: () => _chooseValue(
                            title: 'Concurrent downloads',
                            options: SettingsSampleData.concurrency,
                            selected: _concurrency,
                            onSelected: (value) =>
                                setState(() => _concurrency = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    MobileSettingsGroup(
                      title: 'Engine & Advanced',
                      children: [
                        MobileSettingsOptionRow(
                          title: 'yt-dlp & FFmpeg',
                          value: 'Engine not connected · sample status',
                          monoValue: true,
                          trailing: FilledButton.tonal(
                            onPressed: () =>
                                _showUnavailable('Engine update check'),
                            child: const Text('Check'),
                          ),
                        ),
                        MobileSettingsOptionRow(
                          title: 'Proxy & network',
                          value:
                              'Direct connection · ${_retrySummary(_retries)}',
                          onTap: _chooseNetworkSettings,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Theme is saved; other settings are temporary.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: MobileBottomNavigation(
            selected: MobileHomeDestination.settings,
            onSelected: (destination) {
              switch (destination) {
                case MobileHomeDestination.home:
                  widget.onOpenHome();
                  break;
                case MobileHomeDestination.downloads:
                  widget.onOpenDownloads();
                  break;
                case MobileHomeDestination.history:
                  widget.onOpenHistory();
                  break;
                case MobileHomeDestination.settings:
                  break;
              }
            },
          ),
        ),
      ),
    );
    if (!widget.handleSystemBack) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: scaffold,
    );
  }

  void _handleBack() => (widget.onBack ?? widget.onOpenHome)();

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  Future<void> _chooseTheme() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Theme',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final mode in ThemeMode.values)
                ListTile(
                  title: Text(_themeLabel(mode)),
                  trailing: widget.themeMode == mode
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () {
                    widget.onThemeModeChanged(mode);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseValue({
    required String title,
    required List<String> options,
    required String selected,
    required ValueChanged<String> onSelected,
  }) async {
    final value = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final option in options)
                ListTile(
                  title: Text(option),
                  trailing: option == selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, option),
                ),
            ],
          ),
        ),
      ),
    );
    if (value != null && mounted) onSelected(value);
  }

  Future<void> _chooseNetworkSettings() async {
    final value = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Proxy & network',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Connection settings are local samples; no network engine is connected.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              for (final option in SettingsSampleData.retries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option),
                  trailing: option == _retries ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, option),
                ),
            ],
          ),
        ),
      ),
    );
    if (value != null && mounted) setState(() => _retries = value);
  }

  String _qualityDescription(String value) => switch (value) {
    'Best available (Up to 4K)' => 'Best available · up to 4K',
    '720p HD' => '720p HD',
    _ => '1080p · VP9 / H.264',
  };

  String _concurrencyDescription(String value) => switch (value) {
    '1 task at a time' => 'Max 1 active task',
    '4 simultaneous tasks' => 'Max 4 active tasks',
    _ => 'Max 2 active tasks',
  };

  String _retrySummary(String value) => switch (value) {
    '5 retries · 60s socket timeout' => '5 retries',
    'Unlimited retries' => 'unlimited retries',
    _ => '3 retries',
  };

  void _showUnavailable(String action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$action is not connected; nothing was changed.'),
        ),
      );
  }
}
