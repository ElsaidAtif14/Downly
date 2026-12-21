import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/surface_card.dart';
import '../media_details_sample_data.dart';
import 'media_details_dropdown_field.dart';

class AdvancedOptionsCard extends StatelessWidget {
  const AdvancedOptionsCard({
    super.key,
    required this.container,
    required this.audioFormat,
    required this.filenameController,
    required this.embedSubtitles,
    required this.embedThumbnail,
    required this.onContainerChanged,
    required this.onAudioFormatChanged,
    required this.onEmbedSubtitlesChanged,
    required this.onEmbedThumbnailChanged,
  });
  final String container, audioFormat;
  final TextEditingController filenameController;
  final bool embedSubtitles, embedThumbnail;
  final ValueChanged<String?> onContainerChanged, onAudioFormatChanged;
  final ValueChanged<bool> onEmbedSubtitlesChanged, onEmbedThumbnailChanged;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Advanced options',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              Expanded(
                child: MediaDetailsDropdownField(
                  label: 'Video container',
                  value: container,
                  values: MediaDetailsSampleData.containers,
                  onChanged: onContainerChanged,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: MediaDetailsDropdownField(
                  label: 'Audio format',
                  value: audioFormat,
                  values: MediaDetailsSampleData.audioFormats,
                  onChanged: onAudioFormatChanged,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: filenameController,
          decoration: const InputDecoration(
            labelText: 'Filename template',
            border: OutlineInputBorder(),
          ),
          style: AppTextStyles.monoSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.lg,
          children: [
            _SampleCheckbox(
              label: 'Embed subtitles',
              value: embedSubtitles,
              onChanged: onEmbedSubtitlesChanged,
            ),
            _SampleCheckbox(
              label: 'Embed thumbnail',
              value: embedThumbnail,
              onChanged: onEmbedThumbnailChanged,
            ),
          ],
        ),
      ],
    ),
  );
}

class _SampleCheckbox extends StatelessWidget {
  const _SampleCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
      Text(label, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}
