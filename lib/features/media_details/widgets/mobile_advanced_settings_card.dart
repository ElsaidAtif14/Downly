import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/surface_card.dart';

class MobileAdvancedSettingsCard extends StatelessWidget {
  const MobileAdvancedSettingsCard({
    super.key,
    required this.embedSubtitles,
    required this.embedThumbnail,
    required this.onEmbedSubtitlesChanged,
    required this.onEmbedThumbnailChanged,
  });

  final bool embedSubtitles;
  final bool embedThumbnail;
  final ValueChanged<bool> onEmbedSubtitlesChanged;
  final ValueChanged<bool> onEmbedThumbnailChanged;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Advanced settings',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              'Sample options',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _SampleSwitch(
          label: 'Embed subtitles in file',
          value: embedSubtitles,
          onChanged: onEmbedSubtitlesChanged,
        ),
        _SampleSwitch(
          label: 'Embed cover thumbnail',
          value: embedThumbnail,
          onChanged: onEmbedThumbnailChanged,
        ),
      ],
    ),
  );
}

class _SampleSwitch extends StatelessWidget {
  const _SampleSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: value ? 'On' : 'Off',
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Checkbox(
          value: value,
          onChanged: (checked) => onChanged(checked ?? false),
        ),
      ],
    ),
  );
}
