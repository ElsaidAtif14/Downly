import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class HistoryHeader extends StatelessWidget {
  const HistoryHeader({
    super.key,
    required this.summary,
    required this.onClear,
  });

  final String summary;
  final VoidCallback onClear;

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
            Text('History', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              summary,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        OutlinedButton.icon(
          onPressed: onClear,
          icon: const Icon(Icons.delete_sweep, size: 18),
          label: const Text('Clear history'),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.error,
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
      ],
    );
  }
}
