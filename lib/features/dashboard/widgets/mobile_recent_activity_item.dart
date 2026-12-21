import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/surface_card.dart';
import '../dashboard_sample_data.dart';

class MobileRecentActivityItem extends StatelessWidget {
  const MobileRecentActivityItem({super.key, required this.activity});

  final DashboardRecentData activity;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.standard),
            child: Image.asset(
              activity.thumbnailAsset,
              width: 64,
              height: 36,
              fit: BoxFit.cover,
              semanticLabel: activity.title,
              errorBuilder: (_, _, _) => Container(
                width: 64,
                height: 36,
                color: colors.surfaceContainerHighest,
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image_outlined, size: 18),
              ),
            ),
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
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  activity.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.monoSmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Semantics(
            label: 'Completed sample item',
            child: Icon(
              Icons.check_circle,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSuccess
                  : AppColors.lightSuccess,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
