import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'dashboard_sample_data.dart';
import 'widgets/mobile_active_download_card.dart';
import 'widgets/mobile_bottom_navigation.dart';
import 'widgets/mobile_home_header.dart';
import 'widgets/mobile_home_url_card.dart';
import 'widgets/mobile_recent_activity_item.dart';

class MobileHomeScreen extends StatefulWidget {
  const MobileHomeScreen({
    super.key,
    this.onAnalyzeUrl,
    this.onOpenDownloads,
    this.onOpenHistory,
    this.onOpenSettings,
  });

  final ValueChanged<String>? onAnalyzeUrl;
  final VoidCallback? onOpenDownloads;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSettings;

  @override
  State<MobileHomeScreen> createState() => _MobileHomeScreenState();
}

class _MobileHomeScreenState extends State<MobileHomeScreen> {
  final _urlController = TextEditingController();
  bool _hasUrl = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeDownload = DashboardSampleData.activeDownloads.first;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const MobileHomeHeader(),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MobileHomeUrlCard(
                      controller: _urlController,
                      hasUrl: _hasUrl,
                      onUrlChanged: (value) =>
                          setState(() => _hasUrl = value.trim().isNotEmpty),
                      onClear: _clearUrl,
                      onPaste: _pasteUrl,
                      onAnalyze: _analyzeUrl,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _buildSectionHeader(
                      context,
                      title: 'Active downloads',
                      action: 'See all (2)',
                      onAction: _openDownloads,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    MobileActiveDownloadCard(
                      download: activeDownload,
                      onPause: () => _showMessage(
                        'Pause is a sample control. No real download state changed.',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Sample progress only',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _buildSectionHeader(
                      context,
                      title: 'Recent activity',
                      action: 'History',
                      onAction: _openHistory,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (
                      var index = 0;
                      index < DashboardSampleData.mobileRecentActivity.length;
                      index++
                    ) ...[
                      MobileRecentActivityItem(
                        activity:
                            DashboardSampleData.mobileRecentActivity[index],
                      ),
                      if (index <
                          DashboardSampleData.mobileRecentActivity.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Sample activity · no local files are connected',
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
            selected: MobileHomeDestination.home,
            onSelected: (destination) {
              if (destination == MobileHomeDestination.home) return;
              if (destination == MobileHomeDestination.downloads &&
                  widget.onOpenDownloads != null) {
                widget.onOpenDownloads!();
              } else if (destination == MobileHomeDestination.history &&
                  widget.onOpenHistory != null) {
                widget.onOpenHistory!();
              } else if (destination == MobileHomeDestination.settings &&
                  widget.onOpenSettings != null) {
                widget.onOpenSettings!();
              } else {
                _showUnavailableDestination(destination);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required String action,
    required VoidCallback onAction,
  }) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      TextButton(
        onPressed: onAction,
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        ),
        child: Text(action),
      ),
    ],
  );

  void _clearUrl() {
    _urlController.clear();
    setState(() => _hasUrl = false);
  }

  Future<void> _pasteUrl() async {
    try {
      final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
      if (!mounted) return;
      final value = clipboard?.text?.trim() ?? '';
      if (value.isEmpty) {
        _showMessage('There is no text in the clipboard to paste.');
        return;
      }
      _urlController.text = value;
      setState(() => _hasUrl = true);
      _showMessage('Pasted clipboard text. URL analysis is not connected.');
    } on MissingPluginException {
      _showMessage('Clipboard paste is not available on this platform.');
    } on PlatformException {
      _showMessage('Clipboard paste could not be completed.');
    }
  }

  void _analyzeUrl() {
    final url = _urlController.text.trim();
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      _showMessage('Enter a valid http or https link.');
      return;
    }
    final onAnalyzeUrl = widget.onAnalyzeUrl;
    if (onAnalyzeUrl != null) {
      onAnalyzeUrl(url);
      return;
    }
    _showMessage('URL analysis is not connected. Nothing was analyzed.');
  }

  void _showUnavailableDestination(MobileHomeDestination destination) {
    if (destination == MobileHomeDestination.home) return;
    final label = switch (destination) {
      MobileHomeDestination.home => 'Home',
      MobileHomeDestination.downloads => 'Downloads',
      MobileHomeDestination.history => 'History',
      MobileHomeDestination.settings => 'Settings',
    };
    _showMessage('Mobile $label is not implemented yet.');
  }

  void _openDownloads() {
    final callback = widget.onOpenDownloads;
    if (callback != null) {
      callback();
    } else {
      _showUnavailableDestination(MobileHomeDestination.downloads);
    }
  }

  void _openHistory() {
    final callback = widget.onOpenHistory;
    if (callback != null) {
      callback();
    } else {
      _showUnavailableDestination(MobileHomeDestination.history);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
