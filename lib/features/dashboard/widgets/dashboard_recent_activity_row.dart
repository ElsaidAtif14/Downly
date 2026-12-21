import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../dashboard_sample_data.dart';
import '../../../core/theme/app_colors.dart';
import 'dashboard_thumbnail.dart';

class DashboardRecentActivityRow extends StatelessWidget {
  const DashboardRecentActivityRow({
    super.key,
    required this.activity,
    required this.onOpenFolder,
  });

  final DashboardRecentData activity;
  final VoidCallback onOpenFolder;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          DashboardThumbnail(
            path: activity.thumbnailAsset,
            width: 64,
            height: 36,
            radius: AppRadius.sm,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  activity.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Text(
            activity.detail,
            style: AppTextStyles.monoSmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Icon(Icons.check_circle, size: 20, color: _successColor(context)),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            tooltip: 'Open containing folder',
            onPressed: onOpenFolder,
            icon: const Icon(Icons.folder_open, size: 20),
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: colors.surfaceContainerHighest,
              side: BorderSide(color: colors.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.standard),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _successColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppColors.darkSuccess
      : AppColors.lightSuccess;
}
