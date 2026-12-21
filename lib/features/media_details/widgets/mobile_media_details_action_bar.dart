import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/surface_card.dart';

class MobileMediaDetailsActionBar extends StatelessWidget {
  const MobileMediaDetailsActionBar({
    super.key,
    required this.quality,
    required this.onDownload,
  });

  final String quality;
  final VoidCallback onDownload;

  String get _downloadLabel => switch (quality) {
    '1080p HD' => 'Download 1080p MP4',
    'Audio Only' => 'Download audio',
    _ => 'Download 4K MKV',
  };

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sample size',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text('1.42 GB', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: onDownload,
                icon: const Icon(Icons.download, size: 18),
                label: Text(
                  _downloadLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
