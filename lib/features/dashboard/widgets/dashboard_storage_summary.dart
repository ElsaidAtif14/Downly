import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class DashboardStorageAndEngineSummary extends StatelessWidget {
  const DashboardStorageAndEngineSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final warning = isDark ? AppColors.darkWarning : AppColors.lightWarning;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Storage saved',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '48.2 GB',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.monoSmall.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Engine',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'not connected',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.monoSmall.copyWith(color: warning),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
