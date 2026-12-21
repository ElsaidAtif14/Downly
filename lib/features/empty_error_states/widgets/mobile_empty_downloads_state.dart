import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import 'mobile_state_icon_badge.dart';

class MobileEmptyDownloadsState extends StatelessWidget {
  const MobileEmptyDownloadsState({super.key, required this.onAddDownload});

  final VoidCallback onAddDownload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final muted = dark
        ? AppColors.darkOnSurfaceMuted
        : AppColors.lightOnSurfaceMuted;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          MobileStateIconBadge(
            icon: Icons.download_done,
            size: 56,
            iconSize: 28,
            backgroundColor: colors.surfaceContainerHighest,
            iconColor: muted,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No active downloads',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Paste a video or playlist link on Home to start saving media '
            'offline.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: onAddDownload,
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: AppColors.lightPrimary,
              foregroundColor: AppColors.lightOnPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              textStyle: theme.textTheme.labelMedium,
            ),
            child: const Text('Add download'),
          ),
        ],
      ),
    );
  }
}
