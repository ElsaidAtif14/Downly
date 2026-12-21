import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../queue_sample_data.dart';

class QueueFilterBar extends StatelessWidget {
  const QueueFilterBar({
    super.key,
    required this.searchController,
    required this.priority,
    required this.stateView,
    required this.pendingCount,
    required this.highCount,
    required this.normalCount,
    required this.onSearchChanged,
    required this.onPriorityChanged,
    required this.onStateChanged,
  });

  final TextEditingController searchController;
  final QueuePriority? priority;
  final QueueStateView stateView;
  final int pendingCount;
  final int highCount;
  final int normalCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<QueuePriority?> onPriorityChanged;
  final ValueChanged<QueueStateView> onStateChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final categoryChips = [
      _PriorityChip(
        label: 'All (${highCount + normalCount})',
        selected: priority == null,
        onPressed: () => onPriorityChanged(null),
      ),
      _PriorityChip(
        label: 'High priority ($highCount)',
        selected: priority == QueuePriority.high,
        onPressed: () => onPriorityChanged(QueuePriority.high),
      ),
      _PriorityChip(
        label: 'Normal ($normalCount)',
        selected: priority == QueuePriority.normal,
        onPressed: () => onPriorityChanged(QueuePriority.normal),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                SizedBox(
                  width: 288,
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search queued items...',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      isDense: true,
                      filled: true,
                      fillColor: colors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                    ),
                  ),
                ),
                ...categoryChips,
              ],
            ),
            SegmentedButton<QueueStateView>(
              segments: [
                ButtonSegment(
                  value: QueueStateView.pending,
                  label: Text('Pending ($pendingCount)'),
                ),
                const ButtonSegment(
                  value: QueueStateView.paused,
                  label: Text('Paused'),
                ),
                const ButtonSegment(
                  value: QueueStateView.empty,
                  label: Text('Empty'),
                ),
              ],
              selected: {stateView},
              onSelectionChanged: (value) => onStateChanged(value.first),
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStatePropertyAll(
                  Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onPressed(),
      selectedColor: colors.primaryContainer,
      labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: selected ? colors.onPrimaryContainer : colors.onSurfaceVariant,
      ),
      side: BorderSide(color: colors.outlineVariant),
    );
  }
}
