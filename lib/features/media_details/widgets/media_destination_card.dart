import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/surface_card.dart';

class MediaDestinationCard extends StatelessWidget {
  const MediaDestinationCard({super.key, required this.onUnavailable});
  final ValueChanged<String> onUnavailable;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Download destination',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => onUnavailable('Browse'),
              child: const Text('Browse'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const _PathRow(path: '/home/alex/Videos/Downly'),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '142.8 GB free on local volume · sample',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _PathRow extends StatelessWidget {
  const _PathRow({required this.path});
  final String path;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.folder_outlined, size: 18, color: colors.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              path,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.monoSmall,
            ),
          ),
        ],
      ),
    );
  }
}
