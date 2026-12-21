import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../dashboard_sample_data.dart';
import '../../../core/widgets/surface_card.dart';

class DashboardMetricCard extends StatelessWidget {
  const DashboardMetricCard({super.key, required this.metric});

  final DashboardMetricData metric;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  metric.label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Icon(
                _metricIcon(metric.iconName),
                size: 20,
                color: colors.secondary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  metric.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.displayLarge.copyWith(
                    fontSize: 28,
                    height: 32 / 28,
                  ),
                ),
              ),
              if (metric.unit != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  metric.unit!,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            metric.detail,
            style: AppTextStyles.monoSmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  IconData _metricIcon(String name) => switch (name) {
    'downloading' => Icons.downloading,
    'task_alt' => Icons.task_alt,
    _ => Icons.storage_rounded,
  };
}
