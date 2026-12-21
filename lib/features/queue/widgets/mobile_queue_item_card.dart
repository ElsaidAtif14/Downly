import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../queue_sample_data.dart';

class MobileQueueItemCard extends StatelessWidget {
  const MobileQueueItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  final QueueItemData item;
  final int index;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isHighPriority = item.priority == QueuePriority.high;
    final priorityLabel = isHighPriority ? 'High priority' : 'Normal';
    final priorityColor = isHighPriority
        ? colors.secondary
        : colors.onSurfaceVariant;
    final mutedStyle = AppTextStyles.monoSmall.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Image.asset(
                  item.thumbnailAsset,
                  width: 80,
                  height: 45,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 45,
                    color: colors.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.movie_outlined,
                      size: 18,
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '#${index + 1} · $priorityLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.monoSmall.copyWith(
                              color: priorityColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(item.estimatedSize, style: mutedStyle),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${item.format} · ${_statusLabel(item.status)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mutedStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, thickness: 1, color: colors.outlineVariant),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              _MoveButton(
                tooltip: 'Move up',
                icon: Icons.arrow_upward,
                onPressed: canMoveUp ? onMoveUp : null,
              ),
              _MoveButton(
                tooltip: 'Move down',
                icon: Icons.arrow_downward,
                onPressed: canMoveDown ? onMoveDown : null,
              ),
              const Spacer(),
              TextButton(
                onPressed: onRemove,
                style: TextButton.styleFrom(
                  foregroundColor: colors.error,
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  textStyle: Theme.of(context).textTheme.labelMedium,
                ),
                child: const Text('Remove'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusLabel(QueueItemSampleStatus status) => switch (status) {
    QueueItemSampleStatus.pending => 'Waiting',
    QueueItemSampleStatus.downloading => 'Downloading',
    QueueItemSampleStatus.paused => 'Paused',
  };
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Center(
              child: Opacity(
                opacity: enabled ? 1 : .38,
                child: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: colors.onSurface),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
