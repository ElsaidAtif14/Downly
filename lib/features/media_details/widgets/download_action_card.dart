import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/surface_card.dart';
import '../media_details_sample_data.dart';

class DownloadActionCard extends StatelessWidget {
  const DownloadActionCard({
    super.key,
    required this.compact,
    required this.onUnavailable,
  });
  final bool compact;
  final ValueChanged<String> onUnavailable;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final actions = [
      OutlinedButton(
        onPressed: () => onUnavailable('Add to queue'),
        child: const Text('Add to queue'),
      ),
      FilledButton.icon(
        onPressed: () => onUnavailable('Download'),
        icon: const Icon(Icons.download, size: 18),
        label: const Text('Download 4K MKV'),
      ),
    ];
    return SurfaceCard(
      child: Flex(
        direction: compact ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: compact
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: compact ? 0 : 1,
            child: Column(
              crossAxisAlignment: compact
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated file size',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                Text(
                  MediaDetailsSampleData.estimatedSize,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          if (compact) const SizedBox(height: AppSpacing.md),
          if (!compact) const SizedBox(width: AppSpacing.md),
          if (compact)
            Row(
              children: [
                Expanded(child: actions[0]),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: actions[1]),
              ],
            )
          else
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: actions,
            ),
        ],
      ),
    );
  }
}
