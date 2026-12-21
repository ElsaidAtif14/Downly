import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../history_sample_data.dart';
import 'history_item_actions.dart';
import 'history_status_badge.dart';

class HistoryItemCard extends StatelessWidget {
  const HistoryItemCard({
    super.key,
    required this.record,
    required this.onAction,
    required this.onRemove,
  });

  final HistoryRecordData record;
  final ValueChanged<String> onAction;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 280,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Image.asset(
                      record.thumbnailAsset,
                      width: 56,
                      height: 32,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 56,
                        height: 32,
                        color: colors.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: const Icon(Icons.movie_outlined, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      record.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _Cell(
            width: 130,
            child: Text(
              record.source,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          _Cell(
            width: 170,
            child: Text(
              record.format,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.monoSmall,
            ),
          ),
          _Cell(
            width: 120,
            child: Text(record.size, style: AppTextStyles.monoSmall),
          ),
          _Cell(
            width: 160,
            child: Text(
              record.dateLabel,
              maxLines: 1,
              style: AppTextStyles.monoSmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          _Cell(width: 130, child: HistoryStatusBadge(status: record.status)),
          _Cell(
            width: 200,
            alignEnd: true,
            child: HistoryItemActions(
              status: record.status,
              onAction: (action) {
                if (action == 'Remove entry') {
                  onRemove();
                } else {
                  onAction(action);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.width,
    required this.child,
    this.alignEnd = false,
  });

  final double width;
  final Widget child;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Align(
        alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
        child: child,
      ),
    ),
  );
}
