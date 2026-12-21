import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class PlaylistsHeader extends StatelessWidget {
  const PlaylistsHeader({
    super.key,
    required this.controller,
    required this.onAnalyze,
    required this.onPaste,
  });

  final TextEditingController controller;
  final VoidCallback onAnalyze;
  final VoidCallback onPaste;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Playlists', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Inspect a playlist or channel collection, choose tracks, and batch-queue downloads.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.link),
                  hintText: 'Paste playlist or channel URL',
                ),
                onSubmitted: (_) => onAnalyze(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: onPaste,
              icon: const Icon(Icons.content_paste),
              label: const Text('Paste'),
            ),
            const SizedBox(width: AppSpacing.md),
            FilledButton.icon(
              onPressed: onAnalyze,
              icon: const Icon(Icons.search),
              label: const Text('Analyze playlist'),
            ),
          ],
        ),
      ],
    );
  }
}
