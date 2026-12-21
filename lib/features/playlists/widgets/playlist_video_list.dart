import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/surface_card.dart';
import '../playlists_sample_data.dart';
import 'playlist_video_row.dart';
import 'playlist_empty_state.dart';

class PlaylistVideoList extends StatelessWidget {
  const PlaylistVideoList({
    super.key,
    required this.videos,
    required this.selectedIds,
    required this.onSelectionChanged,
    required this.onDownload,
  });

  final List<PlaylistVideoData> videos;
  final Set<String> selectedIds;
  final ValueChanged<PlaylistVideoData> onSelectionChanged;
  final ValueChanged<PlaylistVideoData> onDownload;

  static const minWidth = 940.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SurfaceCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: constraints.maxWidth < minWidth
                ? minWidth
                : constraints.maxWidth,
            child: Column(
              children: [
                _buildHeader(context),
                if (videos.isEmpty)
                  const PlaylistEmptyState()
                else
                  for (var index = 0; index < videos.length; index++)
                    PlaylistVideoRow(
                      video: videos[index],
                      index: PlaylistsSampleData.videos.indexOf(videos[index]),
                      selected: selectedIds.contains(videos[index].id),
                      onSelectionChanged: (_) =>
                          onSelectionChanged(videos[index]),
                      onDownload: () => onDownload(videos[index]),
                    ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildHeader(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.surfaceContainerHighest.withValues(alpha: .55),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: DefaultTextStyle.merge(
        style: Theme.of(context).textTheme.labelSmall!
            .copyWith(color: colors.onSurfaceVariant, letterSpacing: .5),
        child: Row(
          children: [
            const SizedBox(width: 42, child: Text('#')),
            const SizedBox(width: 124, child: Text('VIDEO')),
            const Expanded(flex: 4, child: Text('TITLE')),
            const SizedBox(width: 90, child: Text('DURATION')),
            const Expanded(flex: 4, child: Text('FORMAT')),
            const SizedBox(
              width: 100,
              child: Text('EST. SIZE', textAlign: TextAlign.end),
            ),
            const SizedBox(
              width: 110,
              child: Text('AVAILABILITY', textAlign: TextAlign.center),
            ),
            const SizedBox(
              width: 132,
              child: Text('ACTION', textAlign: TextAlign.end),
            ),
          ],
        ),
      ),
    );
  }
}
