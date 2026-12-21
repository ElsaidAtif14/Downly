import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/mobile_icon_button.dart';
import 'media_details_sample_data.dart';
import 'widgets/media_details_state_panel.dart';
import 'widgets/mobile_advanced_settings_card.dart';
import 'widgets/mobile_media_details_action_bar.dart';
import 'widgets/mobile_media_options_card.dart';
import 'widgets/mobile_media_preview.dart';
import 'widgets/mobile_quality_selector.dart';

class MobileMediaDetailsScreen extends StatefulWidget {
  const MobileMediaDetailsScreen({
    super.key,
    required this.onBack,
    this.sourceUrl,
    this.state = MediaDetailsState.ready,
    this.thumbnailAsset,
    this.handleSystemBack = true,
  });

  final VoidCallback onBack;
  final String? sourceUrl;
  final MediaDetailsState state;
  final String? thumbnailAsset;
  final bool handleSystemBack;

  @override
  State<MobileMediaDetailsScreen> createState() =>
      _MobileMediaDetailsScreenState();
}

class _MobileMediaDetailsScreenState extends State<MobileMediaDetailsScreen> {
  String _quality = MediaDetailsSampleData.mobileQualityPresets.first;
  String _format = MediaDetailsSampleData.mobileVideoFormats.first;
  String _audioTrack = MediaDetailsSampleData.mobileAudioTracks.first;
  final Set<String> _subtitles = {'English (SRT)', 'German (VTT)'};
  bool _embedSubtitles = true;
  bool _embedThumbnail = true;

  @override
  Widget build(BuildContext context) {
    final ready = widget.state == MediaDetailsState.ready;
    final scaffold = Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _MobileMediaDetailsHeader(onBack: widget.onBack, onCopy: _copyLink),
            Expanded(
              child: ready
                  ? SingleChildScrollView(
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
                          MobileMediaPreview(
                            thumbnailAsset: widget.thumbnailAsset,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          MobileQualitySelector(
                            selected: _quality,
                            onSelected: _selectQuality,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          MobileMediaOptionsCard(
                            format: _format,
                            audioTrack: _audioTrack,
                            subtitles: _subtitles,
                            destination:
                                MediaDetailsSampleData.mobileDestination,
                            onChooseFormat: () => _chooseSingleOption(
                              title: 'Video format & codec',
                              options:
                                  MediaDetailsSampleData.mobileVideoFormats,
                              selected: _format,
                              onSelected: (value) =>
                                  setState(() => _format = value),
                            ),
                            onChooseAudio: () => _chooseSingleOption(
                              title: 'Audio track',
                              options: MediaDetailsSampleData.mobileAudioTracks,
                              selected: _audioTrack,
                              onSelected: (value) =>
                                  setState(() => _audioTrack = value),
                            ),
                            onChooseSubtitles: _chooseSubtitles,
                            onChooseDestination: _showDestinationMessage,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          MobileAdvancedSettingsCard(
                            embedSubtitles: _embedSubtitles,
                            embedThumbnail: _embedThumbnail,
                            onEmbedSubtitlesChanged: (value) =>
                                setState(() => _embedSubtitles = value),
                            onEmbedThumbnailChanged: (value) =>
                                setState(() => _embedThumbnail = value),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Format, track, and advanced selections are sample-only.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    )
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: MediaDetailsStatePanel(state: widget.state),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ready
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: MobileMediaDetailsActionBar(
                  quality: _quality,
                  onDownload: () => _showMessage(
                    'Downloads are not connected. No file was downloaded.',
                  ),
                ),
              ),
            )
          : null,
    );
    if (!widget.handleSystemBack) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) widget.onBack();
      },
      child: scaffold,
    );
  }

  void _selectQuality(String quality) {
    setState(() {
      _quality = quality;
      _format = switch (quality) {
        '1080p HD' => MediaDetailsSampleData.mobileVideoFormats[1],
        'Audio Only' => 'MP3 · 320 kbps',
        _ => MediaDetailsSampleData.mobileVideoFormats.first,
      };
    });
  }

  Future<void> _chooseSingleOption({
    required String title,
    required List<String> options,
    required String selected,
    required ValueChanged<String> onSelected,
  }) async {
    final value = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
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
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              for (final option in options)
                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(option),
                    trailing: selected == option
                        ? Icon(
                            Icons.check,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, option),
                  ),
                ),
              Text(
                'Sample options · not verified against a media source',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (value != null && mounted) onSelected(value);
  }

  Future<void> _chooseSubtitles() async {
    final selected = Set<String>.from(_subtitles);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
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
                  'Subtitles',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                for (final option
                    in MediaDetailsSampleData.mobileSubtitleOptions)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(option),
                    value: option == 'No subtitles'
                        ? selected.isEmpty
                        : selected.contains(option),
                    onChanged: (checked) => setSheetState(() {
                      if (option == 'No subtitles') {
                        selected.clear();
                      } else if (checked == true) {
                        selected.remove('No subtitles');
                        selected.add(option);
                      } else {
                        selected.remove(option);
                      }
                    }),
                  ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Apply sample selection'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted) {
      setState(() {
        _subtitles
          ..clear()
          ..addAll(selected);
      });
    }
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(
      ClipboardData(text: widget.sourceUrl ?? MediaDetailsSampleData.url),
    );
    if (mounted) _showMessage('Link copied. Media details remain sample data.');
  }

  void _showDestinationMessage() => _showMessage(
    'Folder selection is not connected. The displayed path is sample data.',
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _MobileMediaDetailsHeader extends StatelessWidget {
  const _MobileMediaDetailsHeader({required this.onBack, required this.onCopy});

  final VoidCallback onBack;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.lg,
      AppSpacing.xl,
      AppSpacing.md,
    ),
    child: Row(
      children: [
        MobileIconButton(
          tooltip: 'Back to Home',
          onPressed: onBack,
          icon: Icons.arrow_back,
          iconSize: 20,
          backgroundColor: Theme.of(context).colorScheme.surface,
          borderColor: Theme.of(context).colorScheme.outlineVariant,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            'Media details',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        MobileIconButton(
          tooltip: 'Copy link',
          onPressed: onCopy,
          icon: Icons.content_copy,
          iconSize: 20,
          backgroundColor: Theme.of(context).colorScheme.surface,
          borderColor: Theme.of(context).colorScheme.outlineVariant,
        ),
      ],
    ),
  );
}
