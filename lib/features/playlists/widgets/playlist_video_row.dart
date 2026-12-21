import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../playlists_sample_data.dart';

class PlaylistVideoRow extends StatelessWidget {
  const PlaylistVideoRow({
    super.key,
    required this.video,
    required this.index,
    required this.selected,
    required this.onSelectionChanged,
    required this.onDownload,
  });

  final PlaylistVideoData video;
  final int index;
  final bool selected;
  final ValueChanged<bool?> onSelectionChanged;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
        color: selected ? colors.primaryContainer.withValues(alpha: .15) : null,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Text(
              (index + 1).toString().padLeft(2, '0'),
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          SizedBox(
            width: 34,
            child: Checkbox(
              value: selected,
              onChanged: video.isAvailable ? onSelectionChanged : null,
            ),
          ),
          SizedBox(
            width: 112,
            height: 64,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    video.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: colors.surfaceContainerHighest,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                  if (!video.isAvailable)
                    const Center(
                      child: Icon(Icons.lock_outline, color: Colors.white),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 4,
            child: Text(
              video.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: video.isAvailable ? null : colors.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(
            width: 90,
            child: Text(
              video.duration,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          Expanded(
            flex: 4,
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: video.isAvailable
                  ? video.formats
                        .map((format) => _FormatChip(format: format))
                        .toList()
                  : const [_PrivateChip()],
            ),
          ),
          SizedBox(
            width: 100,
            child: Text(
              video.size,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: video.isAvailable ? null : colors.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(
            width: 110,
            child: Center(
              child: video.isAvailable
                  ? const _AvailableBadge()
                  : const _PrivateChip(),
            ),
          ),
          SizedBox(
            width: 132,
            child: Align(
              alignment: Alignment.centerRight,
              child: video.isAvailable
                  ? OutlinedButton.icon(
                      onPressed: onDownload,
                      icon: const Icon(Icons.download_outlined, size: 16),
                      label: const Text('Download'),
                    )
                  : Text(
                      'Unavailable',
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormatChip extends StatelessWidget {
  const _FormatChip({required this.format});
  final String format;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(format, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _AvailableBadge extends StatelessWidget {
  const _AvailableBadge();
  @override
  Widget build(BuildContext context) => _Badge(
    label: 'Available',
    color: Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSuccessTint
        : AppColors.lightSuccessTint,
    foreground: Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSuccess
        : AppColors.lightSuccess,
  );
}

class _PrivateChip extends StatelessWidget {
  const _PrivateChip();
  @override
  Widget build(BuildContext context) => _Badge(
    label: 'Private',
    color: Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkWarningTint
        : AppColors.lightWarningTint,
    foreground: Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkWarning
        : AppColors.lightWarning,
  );
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.color,
    required this.foreground,
  });
  final String label;
  final Color color;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.full),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: foreground),
    ),
  );
}
