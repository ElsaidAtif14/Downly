import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../downloads_sample_data.dart';

class DownloadsHeader extends StatelessWidget {
  const DownloadsHeader({
    super.key,
    required this.onPauseAll,
    required this.onAddUrl,
  });

  final VoidCallback onPauseAll;
  final VoidCallback onAddUrl;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.md,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Downloads', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              DownloadsSampleData.summary,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            OutlinedButton.icon(
              onPressed: onPauseAll,
              icon: const Icon(Icons.pause_circle_outline, size: 18),
              label: const Text('Pause all'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.onSurface,
                side: BorderSide(color: colors.outlineVariant),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: onAddUrl,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add URL'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
