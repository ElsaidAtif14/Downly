import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class SettingsHeader extends StatelessWidget {
  const SettingsHeader({
    super.key,
    required this.onReset,
    required this.onSave,
  });

  final VoidCallback onReset;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.lg,
    runSpacing: AppSpacing.md,
    children: [
      SizedBox(
        width: 570,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settings', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Configure application preferences, download defaults, media engine, and network behavior.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlinedButton(
            onPressed: onReset,
            child: const Text('Reset defaults'),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilledButton.icon(
            onPressed: onSave,
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Save changes'),
          ),
        ],
      ),
    ],
  );
}
