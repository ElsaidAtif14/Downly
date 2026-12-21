import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/mobile_icon_button.dart';
import '../downloads_sample_data.dart';

class MobileDownloadCard extends StatelessWidget {
  const MobileDownloadCard({
    super.key,
    required this.item,
    required this.status,
    required this.onToggle,
    required this.onRetry,
    required this.onRemove,
    required this.onCompletedAction,
  });

  final DownloadItemData item;
  final DownloadStatus status;
  final VoidCallback onToggle;
  final VoidCallback onRetry;
  final VoidCallback onRemove;
  final VoidCallback onCompletedAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final statusColor = switch (status) {
      DownloadStatus.downloading => colors.primary,
      DownloadStatus.paused =>
        dark ? AppColors.darkWarning : AppColors.lightWarning,
      DownloadStatus.waiting => colors.secondary,
      DownloadStatus.completed =>
        dark ? AppColors.darkSuccess : AppColors.lightSuccess,
      DownloadStatus.failed =>
        dark ? AppColors.darkError : AppColors.lightError,
    };
    final isInProgress =
        status == DownloadStatus.downloading ||
        status == DownloadStatus.paused ||
        status == DownloadStatus.waiting;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: status == DownloadStatus.failed
              ? statusColor.withValues(alpha: .45)
              : colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.standard),
                  child: Image.asset(
                    item.thumbnailAsset,
                    width: 80,
                    height: 45,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 80,
                      height: 45,
                      color: colors.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.video_library_outlined,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        item.format,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                if (status == DownloadStatus.downloading ||
                    status == DownloadStatus.paused)
                  _actionButton(
                    tooltip: status == DownloadStatus.downloading
                        ? 'Pause'
                        : 'Resume',
                    icon: status == DownloadStatus.downloading
                        ? Icons.pause
                        : Icons.play_arrow,
                    onPressed: onToggle,
                    color: status == DownloadStatus.paused
                        ? colors.primary
                        : colors.onSurface,
                    background: status == DownloadStatus.paused
                        ? (dark
                              ? AppColors.darkPrimary
                              : AppColors.lightPrimary)
                        : colors.surfaceContainerHighest,
                  )
                else if (status == DownloadStatus.waiting)
                  _actionButton(
                    tooltip: 'Remove',
                    icon: Icons.close,
                    onPressed: onRemove,
                    color: colors.onSurfaceVariant,
                    background: Colors.transparent,
                  )
                else if (status == DownloadStatus.completed)
                  _actionButton(
                    tooltip: 'Open sample file',
                    icon: Icons.play_circle_outline,
                    onPressed: onCompletedAction,
                    color: colors.onSurface,
                    background: colors.surfaceContainerHighest,
                  )
                else
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const Text('Retry'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                    ),
                  ),
              ],
            ),
            if (isInProgress) ...[
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: LinearProgressIndicator(
                  value: item.progress,
                  minHeight: 6,
                  backgroundColor: colors.surfaceContainerHighest,
                  color: status == DownloadStatus.downloading
                      ? AppColors.coralRed
                      : AppColors.indigo,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.amount,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    _progressLabel(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: status == DownloadStatus.downloading
                          ? colors.primary
                          : statusColor,
                    ),
                  ),
                ],
              ),
            ] else if (status == DownloadStatus.completed) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: statusColor),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    item.format.replaceFirst(
                      ' · 320k',
                      ' · ${item.amount.split(' / ').first}',
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                    ),
                  ),
                  const Spacer(),
                  _actionButton(
                    tooltip: 'Remove',
                    icon: Icons.close,
                    onPressed: onRemove,
                    color: colors.onSurfaceVariant,
                    background: Colors.transparent,
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                item.amount,
                style: theme.textTheme.bodySmall?.copyWith(color: statusColor),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _progressLabel() => switch (status) {
    DownloadStatus.downloading => item.telemetry.replaceFirst('00:', ''),
    DownloadStatus.paused => 'Paused · ${(item.progress * 100).round()}%',
    DownloadStatus.waiting => 'Waiting',
    _ => '',
  };

  Widget _actionButton({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
    required Color background,
  }) => MobileIconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: icon,
    iconSize: 19,
    visualSize: 36,
    backgroundColor: background,
    foregroundColor: color,
  );
}
