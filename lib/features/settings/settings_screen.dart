import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'settings_sample_data.dart';
import 'widgets/about_settings_section.dart';
import 'widgets/advanced_settings_section.dart';
import 'widgets/audio_subtitles_settings_section.dart';
import 'widgets/download_settings_section.dart';
import 'widgets/engine_settings_section.dart';
import 'widgets/general_settings_section.dart';
import 'widgets/settings_header.dart';
import 'widgets/settings_section_navigation.dart';
import 'widgets/settings_sidebar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onThemeToggle,
    required this.onOpenHome,
    required this.onOpenDownloads,
    required this.onOpenQueue,
    required this.onOpenPlaylists,
    required this.onOpenHistory,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onThemeToggle;
  final VoidCallback onOpenHome;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenPlaylists;
  final VoidCallback onOpenHistory;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _scrollController = ScrollController();
  final _proxyController = TextEditingController();
  final _sectionKeys = {
    for (final section in SettingsSectionNavigation.sections)
      section: GlobalKey(),
  };

  String _selectedSection = 'General';
  String _language = 'English (US)';
  bool _launchOnStartup = true;
  bool _notifications = true;
  String _quality = '1080p Full HD';
  String _videoFormat = 'MP4 (H.264 / AAC)';
  String _audioFormat = 'MP3 (320 kbps)';
  String _concurrency = '2 simultaneous tasks';
  bool _autoStart = true;
  String _audioLanguage = 'Original track';
  String _subtitleLanguage = 'English (.srt / .vtt)';
  bool _autoSubtitles = true;
  bool _embedMetadata = true;
  bool _automaticEngineUpdates = true;
  String _retries = '3 retries · 30s socket timeout';

  @override
  void dispose() {
    _scrollController.dispose();
    _proxyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Row(
      children: [
        SettingsSidebar(
          onOpenHome: widget.onOpenHome,
          onOpenDownloads: widget.onOpenDownloads,
          onOpenQueue: widget.onOpenQueue,
          onOpenPlaylists: widget.onOpenPlaylists,
          onOpenHistory: widget.onOpenHistory,
          onThemeToggle: widget.onThemeToggle,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              controller: _scrollController,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1152),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SettingsHeader(
                          onReset: _confirmReset,
                          onSave: _saveChanges,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        if (constraints.maxWidth >= 900)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SettingsSectionNavigation(
                                selectedSection: _selectedSection,
                                onSelected: _selectSection,
                              ),
                              const SizedBox(width: AppSpacing.xl),
                              Expanded(child: _buildSections()),
                            ],
                          )
                        else
                          Column(
                            children: [
                              SettingsSectionNavigation(
                                horizontal: true,
                                selectedSection: _selectedSection,
                                onSelected: _selectSection,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _buildSections(),
                            ],
                          ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'Theme preference is saved on this device; all other settings on this screen are temporary.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildSections() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _keyed(
        'General',
        GeneralSettingsSection(
          language: _language,
          onLanguageChanged: (value) => setState(() => _language = value),
          themeMode: widget.themeMode,
          onThemeModeChanged: widget.onThemeModeChanged,
          launchOnStartup: _launchOnStartup,
          onLaunchChanged: (value) => setState(() => _launchOnStartup = value),
          notifications: _notifications,
          onNotificationsChanged: (value) =>
              setState(() => _notifications = value),
        ),
      ),
      const SizedBox(height: AppSpacing.xl),
      _keyed(
        'Downloads',
        DownloadSettingsSection(
          quality: _quality,
          onQualityChanged: (value) => setState(() => _quality = value),
          videoFormat: _videoFormat,
          onVideoFormatChanged: (value) => setState(() => _videoFormat = value),
          audioFormat: _audioFormat,
          onAudioFormatChanged: (value) => setState(() => _audioFormat = value),
          concurrency: _concurrency,
          onConcurrencyChanged: (value) => setState(() => _concurrency = value),
          autoStart: _autoStart,
          onAutoStartChanged: (value) => setState(() => _autoStart = value),
          onBrowse: () => _showUnavailable('Folder selection'),
        ),
      ),
      const SizedBox(height: AppSpacing.xl),
      _keyed(
        'Audio & Subtitles',
        AudioSubtitlesSettingsSection(
          audioLanguage: _audioLanguage,
          onAudioLanguageChanged: (value) =>
              setState(() => _audioLanguage = value),
          subtitleLanguage: _subtitleLanguage,
          onSubtitleLanguageChanged: (value) =>
              setState(() => _subtitleLanguage = value),
          autoSubtitles: _autoSubtitles,
          onAutoSubtitlesChanged: (value) =>
              setState(() => _autoSubtitles = value),
          embedMetadata: _embedMetadata,
          onEmbedMetadataChanged: (value) =>
              setState(() => _embedMetadata = value),
        ),
      ),
      const SizedBox(height: AppSpacing.xl),
      _keyed(
        'Engine',
        EngineSettingsSection(
          automaticUpdates: _automaticEngineUpdates,
          onAutomaticUpdatesChanged: (value) =>
              setState(() => _automaticEngineUpdates = value),
          onCheckUpdates: () => _showUnavailable('Engine update check'),
        ),
      ),
      const SizedBox(height: AppSpacing.xl),
      _keyed(
        'Advanced',
        AdvancedSettingsSection(
          proxyController: _proxyController,
          retries: _retries,
          onRetriesChanged: (value) => setState(() => _retries = value),
          onClearCache: () => _showUnavailable('Cache clearing'),
        ),
      ),
      const SizedBox(height: AppSpacing.xl),
      _keyed(
        'About',
        AboutSettingsSection(
          onLicenses: () => showLicensePage(context: context),
          onGitHub: () => _showUnavailable('GitHub link'),
          onCheckUpdates: () => _showUnavailable('Update check'),
        ),
      ),
    ],
  );

  Widget _keyed(String section, Widget child) =>
      KeyedSubtree(key: _sectionKeys[section], child: child);

  void _selectSection(String section) {
    setState(() => _selectedSection = section);
    final targetContext = _sectionKeys[section]?.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        alignment: .04,
      );
    }
  }

  Future<void> _confirmReset() async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset settings?'),
        content: const Text(
          'Restore the displayed settings defaults for this screen? No system or download-engine settings will be changed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset defaults'),
          ),
        ],
      ),
    );
    if (reset == true && mounted) _resetLocalValues();
  }

  void _resetLocalValues() {
    setState(() {
      _language = SettingsSampleData.languages.first;
      _launchOnStartup = true;
      _notifications = true;
      _quality = '1080p Full HD';
      _videoFormat = SettingsSampleData.videoFormats.first;
      _audioFormat = SettingsSampleData.audioFormats.first;
      _concurrency = SettingsSampleData.concurrency[1];
      _autoStart = true;
      _audioLanguage = SettingsSampleData.audioLanguages.first;
      _subtitleLanguage = SettingsSampleData.subtitleLanguages.first;
      _autoSubtitles = true;
      _embedMetadata = true;
      _automaticEngineUpdates = true;
      _retries = SettingsSampleData.retries.first;
      _proxyController.clear();
    });
    widget.onThemeModeChanged(ThemeMode.dark);
    _showMessage(
      'Displayed defaults restored; theme is saved, other settings remain local.',
    );
  }

  void _saveChanges() => _showMessage(
    'Theme preference is saved automatically; other settings are not persisted.',
  );

  void _showUnavailable(String action) => _showMessage(
    '$action is not connected; no system or engine setting was changed.',
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
