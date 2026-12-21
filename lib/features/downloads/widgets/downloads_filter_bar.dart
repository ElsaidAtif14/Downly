import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../downloads_sample_data.dart';

class DownloadsFilterBar extends StatelessWidget {
  const DownloadsFilterBar({
    super.key,
    required this.selectedStatus,
    required this.searchController,
    required this.onStatusSelected,
    required this.onSearchChanged,
  });

  final DownloadStatus? selectedStatus;
  final TextEditingController searchController;
  final ValueChanged<DownloadStatus?> onStatusSelected;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final filter in DownloadsSampleData.filters)
          ChoiceChip(
            label: Text('${filter.label} (${filter.count})'),
            selected: selectedStatus == filter.status,
            onSelected: (_) => onStatusSelected(filter.status),
            selectedColor: colors.primaryContainer,
            labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: selectedStatus == filter.status
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
            ),
            side: BorderSide(
              color: selectedStatus == filter.status
                  ? colors.primary.withValues(alpha: .55)
                  : colors.outlineVariant,
            ),
          ),
        SizedBox(
          width: 240,
          child: TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search downloads',
              prefixIcon: const Icon(Icons.search, size: 18),
              isDense: true,
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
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
      ],
    );
  }
}
