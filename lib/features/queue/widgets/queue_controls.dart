import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class QueueControls extends StatelessWidget {
  const QueueControls({
    super.key,
    required this.isPaused,
    required this.isEmpty,
    required this.onClear,
    required this.onPauseResume,
    required this.onStartAll,
  });

  final bool isPaused;
  final bool isEmpty;
  final VoidCallback onClear;
  final VoidCallback onPauseResume;
  final VoidCallback onStartAll;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      OutlinedButton.icon(
        onPressed: isEmpty ? null : onClear,
        icon: const Icon(Icons.delete_sweep, size: 18),
        label: const Text('Clear queue'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
        ),
      ),
      OutlinedButton.icon(
        onPressed: isEmpty ? null : onPauseResume,
        icon: Icon(
          isPaused ? Icons.play_circle_outline : Icons.pause_circle_outline,
          size: 18,
        ),
        label: Text(isPaused ? 'Resume queue' : 'Pause queue'),
      ),
      FilledButton.icon(
        onPressed: isEmpty ? null : onStartAll,
        icon: const Icon(Icons.play_arrow, size: 18),
        label: const Text('Start all'),
      ),
    ],
  );
}
