import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../queue_sample_data.dart';

class QueueItemActions extends StatelessWidget {
  const QueueItemActions({
    super.key,
    required this.status,
    required this.isFirst,
    required this.isLast,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onStatusAction,
    required this.onRemove,
  });

  final QueueItemSampleStatus status;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onStatusAction;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final statusLabel = switch (status) {
      QueueItemSampleStatus.pending => 'Start now',
      QueueItemSampleStatus.downloading => 'Pause item',
      QueueItemSampleStatus.paused => 'Resume item',
    };
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.xs,
      children: [
        IconButton(
          tooltip: 'Move up',
          onPressed: isFirst ? null : onMoveUp,
          icon: const Icon(Icons.arrow_upward, size: 18),
          visualDensity: VisualDensity.compact,
        ),
        IconButton(
          tooltip: 'Move down',
          onPressed: isLast ? null : onMoveDown,
          icon: const Icon(Icons.arrow_downward, size: 18),
          visualDensity: VisualDensity.compact,
        ),
        IconButton(
          tooltip: statusLabel,
          onPressed: onStatusAction,
          icon: Icon(
            status == QueueItemSampleStatus.downloading
                ? Icons.pause
                : status == QueueItemSampleStatus.paused
                ? Icons.play_arrow
                : Icons.play_arrow,
            size: 18,
          ),
          visualDensity: VisualDensity.compact,
          style: IconButton.styleFrom(
            backgroundColor: status == QueueItemSampleStatus.pending
                ? colors.primary
                : colors.surfaceContainerHighest,
            foregroundColor: status == QueueItemSampleStatus.pending
                ? colors.onPrimary
                : colors.onSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.standard),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Remove from queue',
          onPressed: onRemove,
          icon: const Icon(Icons.close, size: 18),
          visualDensity: VisualDensity.compact,
          style: IconButton.styleFrom(
            foregroundColor: isDark ? AppColors.darkError : colors.error,
            backgroundColor: colors.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.standard),
            ),
          ),
        ),
      ],
    );
  }
}
