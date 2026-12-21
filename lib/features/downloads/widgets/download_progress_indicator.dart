import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../downloads_sample_data.dart';

class DownloadProgressIndicator extends StatelessWidget {
  const DownloadProgressIndicator({
    super.key,
    required this.progress,
    required this.status,
  });

  final double progress;
  final DownloadStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = switch (status) {
      DownloadStatus.paused => AppColors.indigo,
      DownloadStatus.completed =>
        isDark ? AppColors.darkSuccess : AppColors.lightSuccess,
      DownloadStatus.failed => colors.primary,
      _ => AppColors.coralRed,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: colors.surfaceContainerHighest,
            color: color,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${(progress * 100).round()}%',
          style: AppTextStyles.monoSmall.copyWith(
            color: status == DownloadStatus.failed
                ? colors.error
                : status == DownloadStatus.completed
                ? (isDark ? AppColors.darkSuccess : AppColors.lightSuccess)
                : colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
