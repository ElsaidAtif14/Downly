import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class HistoryEmptyState extends StatelessWidget {
  const HistoryEmptyState({
    super.key,
    required this.isFiltered,
    required this.onReset,
    required this.onAddMedia,
  });

  final bool isFiltered;
  final VoidCallback onReset;
  final VoidCallback onAddMedia;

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
          Icon(
            isFiltered ? Icons.search_off : Icons.history,
            size: 40,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            isFiltered ? 'No history entries found' : 'Your history is empty',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isFiltered
                ? 'Try a different search or filter.'
                : 'Completed and failed downloads will appear here.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (isFiltered)
            TextButton(onPressed: onReset, child: const Text('Clear filters'))
          else
            FilledButton.icon(
              onPressed: onAddMedia,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add media URL'),
            ),
        ],
      ),
    );
  }
}
