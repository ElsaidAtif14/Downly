import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../queue_sample_data.dart';
import 'queue_item_actions.dart';
import 'queue_item_status.dart';

class QueueItemCard extends StatelessWidget {
  const QueueItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.itemCount,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onStatusAction,
    required this.onRemove,
  });

  final QueueItemData item;
  final int index;
  final int itemCount;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onStatusAction;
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
          _Cell(
            width: 80,
            child: Row(
              children: [
                Icon(
                  Icons.drag_indicator,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text('#${index + 1}', style: AppTextStyles.monoMedium),
              ],
            ),
          ),
          SizedBox(
            width: 280,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Image.asset(
                      item.thumbnailAsset,
                      width: 64,
                      height: 36,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 64,
                        height: 36,
                        color: colors.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: const Icon(Icons.movie_outlined, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${item.source} · ${item.destination}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _Cell(
            width: 205,
            child: Text(
              item.format,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.monoSmall,
            ),
          ),
          _Cell(
            width: 125,
            child: Text(item.estimatedSize, style: AppTextStyles.monoSmall),
          ),
          _Cell(width: 120, child: _PriorityBadge(priority: item.priority)),
          _Cell(
            width: 155,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                QueueItemStatus(status: item.status, index: index),
                if (item.status == QueueItemSampleStatus.downloading) ...[
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    width: 112,
                    child: LinearProgressIndicator(
                      value: item.progress,
                      minHeight: 4,
                      backgroundColor: colors.surfaceContainerHighest,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${(item.progress * 100).round()}% · sample',
                    style: AppTextStyles.monoSmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          _Cell(
            width: 200,
            alignEnd: true,
            child: QueueItemActions(
              status: item.status,
              isFirst: index == 0,
              isLast: index == itemCount - 1,
              onMoveUp: onMoveUp,
              onMoveDown: onMoveDown,
              onStatusAction: onStatusAction,
              onRemove: onRemove,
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

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});

  final QueuePriority priority;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final high = priority == QueuePriority.high;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: high ? colors.primaryContainer : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        high ? 'High' : 'Normal',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: high ? colors.onPrimaryContainer : colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
