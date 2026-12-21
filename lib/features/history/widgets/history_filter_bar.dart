import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../history_sample_data.dart';

class HistoryFilterBar extends StatelessWidget {
  const HistoryFilterBar({
    super.key,
    required this.searchController,
    required this.dateRange,
    required this.status,
    required this.mediaType,
    required this.onSearchChanged,
    required this.onDateRangeChanged,
    required this.onStatusChanged,
    required this.onMediaTypeChanged,
  });

  final TextEditingController searchController;
  final HistoryDateRange dateRange;
  final HistoryStatus? status;
  final HistoryMediaType? mediaType;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<HistoryDateRange> onDateRangeChanged;
  final ValueChanged<HistoryStatus?> onStatusChanged;
  final ValueChanged<HistoryMediaType?> onMediaTypeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(
              width: 360,
              child: TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  labelText: 'Search history',
                  hintText: 'Search by title, source, or format...',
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
            SizedBox(
              width: 170,
              child: DropdownButtonFormField<HistoryDateRange>(
                initialValue: dateRange,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: HistoryDateRange.last7Days,
                    child: Text('Last 7 days'),
                  ),
                  DropdownMenuItem(
                    value: HistoryDateRange.last30Days,
                    child: Text('Last 30 days'),
                  ),
                  DropdownMenuItem(
                    value: HistoryDateRange.allTime,
                    child: Text('All time'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) onDateRangeChanged(value);
                },
              ),
            ),
            SizedBox(
              width: 170,
              child: DropdownButtonFormField<HistoryStatus?>(
                initialValue: status,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: null, child: Text('All statuses')),
                  DropdownMenuItem(
                    value: HistoryStatus.completed,
                    child: Text('Completed'),
                  ),
                  DropdownMenuItem(
                    value: HistoryStatus.failed,
                    child: Text('Failed'),
                  ),
                  DropdownMenuItem(
                    value: HistoryStatus.cancelled,
                    child: Text('Cancelled'),
                  ),
                ],
                onChanged: onStatusChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _MediaTypeChip(
              label: 'All',
              selected: mediaType == null,
              onPressed: () => onMediaTypeChanged(null),
            ),
            _MediaTypeChip(
              label: 'Video',
              selected: mediaType == HistoryMediaType.video,
              onPressed: () => onMediaTypeChanged(HistoryMediaType.video),
            ),
            _MediaTypeChip(
              label: 'Audio',
              selected: mediaType == HistoryMediaType.audio,
              onPressed: () => onMediaTypeChanged(HistoryMediaType.audio),
            ),
            _MediaTypeChip(
              label: 'Playlist',
              selected: mediaType == HistoryMediaType.playlist,
              onPressed: () => onMediaTypeChanged(HistoryMediaType.playlist),
            ),
          ],
        ),
      ],
    );
  }
}

class _MediaTypeChip extends StatelessWidget {
  const _MediaTypeChip({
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
