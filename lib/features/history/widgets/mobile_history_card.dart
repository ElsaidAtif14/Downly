import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/mobile_icon_button.dart';
import '../history_sample_data.dart';
import 'history_status_badge.dart';

class MobileHistoryCard extends StatelessWidget {
  const MobileHistoryCard({
    super.key,
    required this.record,
    required this.selected,
    required this.onSelect,
    required this.onOpen,
    required this.onRetry,
  });

  final HistoryRecordData record;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onOpen;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.standard),
                child: Image.asset(
                  record.thumbnailAsset,
                  width: 80,
                  height: 45,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 80,
                    height: 45,
                    color: colors.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.movie_outlined,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${record.format} · ${record.size}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${record.source} · ${record.dateLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        HistoryStatusBadge(status: record.status),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              MobileIconButton(
                tooltip: record.status == HistoryStatus.failed
                    ? 'Retry sample'
                    : 'Open sample item',
                onPressed: record.status == HistoryStatus.failed
                    ? onRetry
                    : onOpen,
                icon: record.status == HistoryStatus.failed
                    ? Icons.refresh
                    : Icons.play_arrow,
                iconSize: 20,
                backgroundColor: colors.surfaceContainerHighest,
                foregroundColor: colors.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
