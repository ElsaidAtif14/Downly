import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class QueueEmptyState extends StatelessWidget {
  const QueueEmptyState({
    super.key,
    required this.onAddMedia,
    this.isFiltered = false,
  });

  final VoidCallback onAddMedia;
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(Icons.queue_music, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            isFiltered
                ? 'No queued items found'
                : 'Your download queue is empty',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              isFiltered ? 'Try another search or priority filter.' : 'Add a video, audio track, or playlist from Home to schedule downloads automatically.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: onAddMedia,
            icon: const Icon(Icons.add, size: 18),
            label: Text(isFiltered ? 'Clear filters' : 'Add media URL'),
          ),
        ],
      ),
    );
  }
}
