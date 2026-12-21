import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../queue_sample_data.dart';

class QueueItemStatus extends StatelessWidget {
  const QueueItemStatus({super.key, required this.status, required this.index});

  final QueueItemSampleStatus status;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (label, background, foreground) = switch (status) {
      QueueItemSampleStatus.pending => (
        index == 0 ? 'Next up' : 'Queued',
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      QueueItemSampleStatus.downloading => (
        'Downloading',
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      QueueItemSampleStatus.paused => (
        'Paused',
        isDark ? AppColors.darkWarningTint : AppColors.lightWarningTint,
        isDark ? AppColors.darkWarning : AppColors.lightWarning,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground),
      ),
    );
  }
}
