import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'media_details_sample_data.dart';
import 'widgets/advanced_options_card.dart';
import 'widgets/download_action_card.dart';
import 'widgets/format_tracks_card.dart';
import 'widgets/media_details_header.dart';
import 'widgets/media_details_sample_notice.dart';
import 'widgets/media_details_sidebar.dart';
import 'widgets/media_details_state_panel.dart';
import 'widgets/media_destination_card.dart';
import 'widgets/media_preview_card.dart';
import 'widgets/quality_presets_card.dart';

class MediaDetailsScreen extends StatefulWidget {
  const MediaDetailsScreen({
    super.key,
    required this.onBack,
    required this.onOpenDownloads,
    required this.onOpenQueue,
    required this.onOpenHistory,
    required this.onOpenPlaylists,
    required this.onOpenSettings,
    required this.onThemeToggle,
    this.state = MediaDetailsState.ready,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenPlaylists;
  final VoidCallback onOpenSettings;
  final VoidCallback onThemeToggle;
  final MediaDetailsState state;

  @override
  State<MediaDetailsScreen> createState() => _MediaDetailsScreenState();
}

class _MediaDetailsScreenState extends State<MediaDetailsScreen> {
  String _preset = MediaDetailsSampleData.presets.first;
  String _resolution = MediaDetailsSampleData.resolutions.first;
  String _codec = MediaDetailsSampleData.codecs.first;
  String _frameRate = MediaDetailsSampleData.frameRates.first;
  String _audioTrack = MediaDetailsSampleData.audioTracks.first;
  String _container = MediaDetailsSampleData.containers.first;
  String _audioFormat = MediaDetailsSampleData.audioFormats.first;
  late final TextEditingController _filenameController;
  final Set<String> _subtitles = {'English (SRT)', 'German (VTT)'};
  bool _embedSubtitles = true;
  bool _embedThumbnail = true;

  @override
  void initState() {
    super.initState();
    _filenameController = TextEditingController(
      text: MediaDetailsSampleData.filenameTemplate,
    );
  }

  @override
  void dispose() {
    _filenameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width - 240;
    return Scaffold(
      body: Row(
        children: [
          MediaDetailsSidebar(
            onThemeToggle: widget.onThemeToggle,
            onBack: widget.onBack,
            onOpenDownloads: widget.onOpenDownloads,
            onOpenQueue: widget.onOpenQueue,
            onOpenHistory: widget.onOpenHistory,
            onOpenPlaylists: widget.onOpenPlaylists,
            onOpenSettings: widget.onOpenSettings,
            onUnavailable: _showUnavailable,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1152),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: _buildContent(context, width),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, double width) {
    if (widget.state != MediaDetailsState.ready) {
      return MediaDetailsStatePanel(state: widget.state);
    }
    final compact = width < 900;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MediaDetailsHeader(onBack: widget.onBack),
        const SizedBox(height: AppSpacing.xl),
        const MediaDetailsSampleNotice(),
        const SizedBox(height: AppSpacing.lg),
        if (width < 760)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _leftColumn(context),
              const SizedBox(height: AppSpacing.xl),
              _rightColumn(context, compact),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: _leftColumn(context)),
              const SizedBox(width: AppSpacing.xl),
              Expanded(flex: 7, child: _rightColumn(context, compact)),
            ],
          ),
      ],
    );
  }

  Widget _leftColumn(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MediaPreviewCard(onUnavailable: _showUnavailable),
      const SizedBox(height: AppSpacing.lg),
      MediaDestinationCard(onUnavailable: _showUnavailable),
    ],
  );

  Widget _rightColumn(BuildContext context, bool compact) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      QualityPresetsCard(
        selected: _preset,
        onSelected: (value) => setState(() => _preset = value),
      ),
      const SizedBox(height: AppSpacing.lg),
      FormatTracksCard(
        resolution: _resolution,
        codec: _codec,
        frameRate: _frameRate,
        audioTrack: _audioTrack,
        subtitles: _subtitles,
        onResolutionChanged: (v) => setState(() => _resolution = v!),
        onCodecChanged: (v) => setState(() => _codec = v!),
        onFrameRateChanged: (v) => setState(() => _frameRate = v!),
        onAudioTrackChanged: (v) => setState(() => _audioTrack = v!),
        onRemoveSubtitle: (v) => setState(() => _subtitles.remove(v)),
      ),
      const SizedBox(height: AppSpacing.lg),
      AdvancedOptionsCard(
        container: _container,
        audioFormat: _audioFormat,
        filenameController: _filenameController,
        embedSubtitles: _embedSubtitles,
        embedThumbnail: _embedThumbnail,
        onContainerChanged: (v) => setState(() => _container = v!),
        onAudioFormatChanged: (v) => setState(() => _audioFormat = v!),
        onEmbedSubtitlesChanged: (v) => setState(() => _embedSubtitles = v),
        onEmbedThumbnailChanged: (v) => setState(() => _embedThumbnail = v),
      ),
      const SizedBox(height: AppSpacing.lg),
      DownloadActionCard(compact: compact, onUnavailable: _showUnavailable),
    ],
  );

  void _showUnavailable(String action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$action is a sample control.')));
  }
}
