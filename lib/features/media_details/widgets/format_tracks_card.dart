import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/surface_card.dart';
import '../media_details_sample_data.dart';
import 'media_details_dropdown_field.dart';

class FormatTracksCard extends StatelessWidget {
  const FormatTracksCard({
    super.key,
    required this.resolution,
    required this.codec,
    required this.frameRate,
    required this.audioTrack,
    required this.subtitles,
    required this.onResolutionChanged,
    required this.onCodecChanged,
    required this.onFrameRateChanged,
    required this.onAudioTrackChanged,
    required this.onRemoveSubtitle,
  });
  final String resolution, codec, frameRate, audioTrack;
  final Set<String> subtitles;
  final ValueChanged<String?> onResolutionChanged,
      onCodecChanged,
      onFrameRateChanged,
      onAudioTrackChanged;
  final ValueChanged<String> onRemoveSubtitle;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Format & tracks', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 420 ? 1 : 2;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: columns == 1 ? 5.5 : 3.35,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              children: [
                MediaDetailsDropdownField(
                  label: 'Resolution',
                  value: resolution,
                  values: MediaDetailsSampleData.resolutions,
                  onChanged: onResolutionChanged,
                ),
                MediaDetailsDropdownField(
                  label: 'Video codec',
                  value: codec,
                  values: MediaDetailsSampleData.codecs,
                  onChanged: onCodecChanged,
                ),
                MediaDetailsDropdownField(
                  label: 'Frame rate',
                  value: frameRate,
                  values: MediaDetailsSampleData.frameRates,
                  onChanged: onFrameRateChanged,
                ),
                MediaDetailsDropdownField(
                  label: 'Audio track',
                  value: audioTrack,
                  values: MediaDetailsSampleData.audioTracks,
                  onChanged: onAudioTrackChanged,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Subtitles', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final subtitle in subtitles)
              InputChip(
                label: Text(subtitle),
                onDeleted: () => onRemoveSubtitle(subtitle),
              ),
          ],
        ),
      ],
    ),
  );
}
