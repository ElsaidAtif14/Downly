import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_spacing.dart';
import 'playlists_sample_data.dart';
import 'widgets/playlist_overview_card.dart';
import 'widgets/playlist_video_list.dart';
import 'widgets/playlists_header.dart';
import 'widgets/playlists_sidebar.dart';

class PlaylistsScreen extends StatefulWidget {
  const PlaylistsScreen({
    super.key,
    required this.onOpenHome,
    required this.onOpenDownloads,
    required this.onOpenQueue,
    required this.onOpenHistory,
    required this.onThemeToggle,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenHome;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenHistory;
  final VoidCallback onThemeToggle;
  final VoidCallback onOpenSettings;

  @override
  State<PlaylistsScreen> createState() => _PlaylistsScreenState();
}

class _PlaylistsScreenState extends State<PlaylistsScreen> {
  final _urlController = TextEditingController();
  Set<String> _selectedIds = {...PlaylistsSampleData.initiallySelected};

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videos = PlaylistsSampleData.videos;
    final availableIds = PlaylistsSampleData.videos
        .where((video) => video.isAvailable)
        .map((video) => video.id)
        .toSet();
    final allSelected =
        availableIds.isNotEmpty && _selectedIds.containsAll(availableIds);

    return Scaffold(
      body: Row(
        children: [
          PlaylistsSidebar(
            onOpenHome: widget.onOpenHome,
            onOpenDownloads: widget.onOpenDownloads,
            onOpenQueue: widget.onOpenQueue,
            onOpenHistory: widget.onOpenHistory,
            onThemeToggle: widget.onThemeToggle,
            onOpenSettings: widget.onOpenSettings,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1152),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PlaylistsHeader(
                          controller: _urlController,
                          onAnalyze: _showAnalyzeNotice,
                          onPaste: _pasteUrl,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        PlaylistOverviewCard(
                          selectedCount: _selectedIds.length,
                          selectedIds: _selectedIds,
                          allSelected: allSelected,
                          onToggleAll: _toggleAll,
                          onDownloadAll: () =>
                              _showSampleAction('Download entire playlist'),
                          onDownloadSelected: () =>
                              _showSampleAction('Download selected'),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Text(
                              'Playlist videos',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '${PlaylistsSampleData.videoCount}',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        PlaylistVideoList(
                          videos: videos,
                          selectedIds: _selectedIds,
                          onSelectionChanged: _toggleVideo,
                          onDownload: (video) =>
                              _showSampleAction('Download ${video.title}'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Sample playlist only · analysis and downloads are not connected',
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
        ],
      ),
    );
  }

  void _toggleVideo(PlaylistVideoData video) {
    setState(() {
      if (_selectedIds.contains(video.id)) {
        _selectedIds.remove(video.id);
      } else {
        _selectedIds.add(video.id);
      }
    });
  }

  void _toggleAll() {
    final availableIds = PlaylistsSampleData.videos
        .where((video) => video.isAvailable)
        .map((video) => video.id)
        .toSet();
    setState(
      () => _selectedIds = _selectedIds.containsAll(availableIds)
          ? {}
          : availableIds,
    );
  }

  void _showAnalyzeNotice() {
    _showMessage('Playlist analysis is a sample control and is not connected.');
  }

  Future<void> _pasteUrl() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = clipboard?.text?.trim();
    if (text == null || text.isEmpty) {
      _showMessage('The clipboard has no text to paste.');
      return;
    }
    setState(() => _urlController.text = text);
    _showMessage('Pasted clipboard text. Playlist analysis is not connected.');
  }

  void _showSampleAction(String action) {
    _showMessage('$action is a sample control; no download will start.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
