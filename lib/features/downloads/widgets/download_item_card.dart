import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../downloads_sample_data.dart';
import 'download_progress_indicator.dart';
import 'download_status_badge.dart';

class DownloadItemCard extends StatelessWidget {
  const DownloadItemCard({
    super.key,
    required this.item,
    required this.onSampleAction,
  });

  final DownloadItemData item;
  final ValueChanged<String> onSampleAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sizeColor = item.status == DownloadStatus.failed
        ? colors.error
        : colors.onSurfaceVariant;
    return Container(
      constraints: const BoxConstraints(minHeight: 84),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 280,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Image.asset(
                      item.thumbnailAsset,
                      width: 64,
                      height: 36,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 64,
                        height: 36,
                        color: colors.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: const Icon(Icons.movie_outlined, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.amount,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.monoSmall.copyWith(
                            color: sizeColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _Cell(
            width: 130,
            child: Text(item.format, style: AppTextStyles.monoSmall),
          ),
          _Cell(
            width: 145,
            child: DownloadProgressIndicator(
              progress: item.progress,
              status: item.status,
            ),
          ),
          _Cell(
            width: 170,
            child: Text(
              item.telemetry,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.monoSmall.copyWith(
                color: item.telemetry == '—' || item.telemetry == 'Done'
                    ? colors.onSurfaceVariant
                    : colors.onSurface,
              ),
            ),
          ),
          _Cell(width: 145, child: DownloadStatusBadge(status: item.status)),
          _Cell(width: 160, alignEnd: true, child: _actions(context)),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final buttons = switch (item.status) {
      DownloadStatus.downloading => [
        _SampleAction(Icons.pause, 'Pause'),
        _SampleAction(Icons.close, 'Cancel'),
      ],
      DownloadStatus.paused => [
        _SampleAction(Icons.play_arrow, 'Resume'),
        _SampleAction(Icons.close, 'Cancel'),
      ],
      DownloadStatus.waiting => [_SampleAction(Icons.close, 'Cancel')],
      DownloadStatus.completed => [
        _SampleAction(Icons.play_circle_outline, 'Open file'),
        _SampleAction(Icons.folder_open, 'Open containing folder'),
      ],
      DownloadStatus.failed => [
        _SampleAction(Icons.refresh, 'Retry download'),
        _SampleAction(Icons.close, 'Cancel'),
      ],
    };
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.xs,
      children: [
        for (final action in buttons)
          IconButton(
            tooltip: action.label,
            onPressed: () => onSampleAction(action.label),
            icon: Icon(action.icon, size: 18),
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
              foregroundColor: action.label == 'Cancel'
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.onSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.standard),
              ),
            ),
          ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.width,
    required this.child,
    this.alignEnd = false,
  });

  final double width;
  final Widget child;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Align(
        alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
        child: child,
      ),
    ),
  );
}

class _SampleAction {
  const _SampleAction(this.icon, this.label);
  final IconData icon;
  final String label;
}
