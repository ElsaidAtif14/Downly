import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../downloads_sample_data.dart';

class DownloadStatusBadge extends StatelessWidget {
  const DownloadStatusBadge({super.key, required this.status});

  final DownloadStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (label, background, foreground) = switch (status) {
      DownloadStatus.downloading => (
        'Downloading',
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      DownloadStatus.paused => (
        'Paused',
        isDark ? AppColors.darkWarningTint : AppColors.lightWarningTint,
        isDark ? AppColors.darkWarning : AppColors.lightWarning,
      ),
      DownloadStatus.waiting => (
        'Waiting',
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      DownloadStatus.completed => (
        'Completed',
        isDark ? AppColors.darkSuccessTint : AppColors.lightSuccessTint,
        isDark ? AppColors.darkSuccess : AppColors.lightSuccess,
      ),
      DownloadStatus.failed => (
        'Failed',
        isDark ? AppColors.darkErrorTint : AppColors.lightErrorTint,
        isDark ? AppColors.darkError : AppColors.lightError,
      ),
    };
    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
