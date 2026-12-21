import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../history_sample_data.dart';

class HistoryStatusBadge extends StatelessWidget {
  const HistoryStatusBadge({super.key, required this.status});

  final HistoryStatus status;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final (label, background, foreground) = switch (status) {
      HistoryStatus.completed => (
        'Completed',
        isDark ? AppColors.darkSuccessTint : AppColors.lightSuccessTint,
        isDark ? AppColors.darkSuccess : AppColors.lightSuccess,
      ),
      HistoryStatus.failed => (
        'Failed',
        isDark ? AppColors.darkErrorTint : AppColors.lightErrorTint,
        isDark ? AppColors.darkError : AppColors.lightError,
      ),
      HistoryStatus.cancelled => (
        'Cancelled',
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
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
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground),
      ),
    );
  }
}
