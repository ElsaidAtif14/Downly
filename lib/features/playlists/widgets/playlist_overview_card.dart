import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/surface_card.dart';
import '../playlists_sample_data.dart';

class PlaylistOverviewCard extends StatelessWidget {
  const PlaylistOverviewCard({
    super.key,
    required this.selectedCount,
    required this.selectedIds,
    required this.onToggleAll,
    required this.allSelected,
    required this.onDownloadAll,
    required this.onDownloadSelected,
  });

  final int selectedCount;
  final Set<String> selectedIds;
  final bool allSelected;
  final VoidCallback onToggleAll;
  final VoidCallback onDownloadAll;
  final VoidCallback onDownloadSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectedSize = PlaylistsSampleData.videos
        .where((video) => video.isAvailable && selectedIds.contains(video.id))
        .fold<int>(0, (total, video) {
          final megabytes = int.tryParse(video.size.split(' ').first) ?? 0;
          return total + megabytes;
        });
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.playlist_play,
                  color: colors.onSecondaryContainer,
                  size: 30,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YouTube Playlist',
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${PlaylistsSampleData.creator}  ·  ${PlaylistsSampleData.playlistTitle}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${PlaylistsSampleData.videoCount} videos  ·  ${PlaylistsSampleData.totalSize} total  ·  $selectedCount selected (${(selectedSize / 1000).toStringAsFixed(2)} GB)',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onToggleAll,
                icon: Icon(allSelected ? Icons.deselect : Icons.select_all),
                label: Text(allSelected ? 'Deselect all' : 'Select all'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Divider(height: 1, color: colors.outlineVariant),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: onDownloadAll,
                icon: const Icon(Icons.playlist_add_check),
                label: const Text('Download entire playlist'),
              ),
              OutlinedButton.icon(
                onPressed: selectedCount == 0 ? null : onDownloadSelected,
                icon: const Icon(Icons.download),
                label: Text('Download selected ($selectedCount)'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
