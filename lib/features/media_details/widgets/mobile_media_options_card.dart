import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/surface_card.dart';

class MobileMediaOptionsCard extends StatelessWidget {
  const MobileMediaOptionsCard({
    super.key,
    required this.format,
    required this.audioTrack,
    required this.subtitles,
    required this.destination,
    required this.onChooseFormat,
    required this.onChooseAudio,
    required this.onChooseSubtitles,
    required this.onChooseDestination,
  });

  final String format;
  final String audioTrack;
  final Set<String> subtitles;
  final String destination;
  final VoidCallback onChooseFormat;
  final VoidCallback onChooseAudio;
  final VoidCallback onChooseSubtitles;
  final VoidCallback onChooseDestination;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        _MediaOptionRow(
          label: 'Video format & codec',
          value: format,
          onTap: onChooseFormat,
        ),
        _MediaOptionRow(
          label: 'Audio track',
          value: audioTrack,
          onTap: onChooseAudio,
        ),
        _MediaOptionRow(
          label: 'Subtitles',
          value: subtitles.isEmpty ? 'None' : subtitles.join(', '),
          onTap: onChooseSubtitles,
        ),
        _MediaOptionRow(
          label: 'Save destination',
          value: destination,
          icon: Icons.folder_open_outlined,
          mono: true,
          onTap: onChooseDestination,
        ),
      ],
    ),
  );
}

class _MediaOptionRow extends StatelessWidget {
  const _MediaOptionRow({
    required this.label,
    required this.value,
    required this.onTap,
    this.icon = Icons.expand_more,
    this.mono = false,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final IconData icon;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '$label: $value',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: mono
                          ? AppTextStyles.monoSmall
                          : Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(icon, size: 20, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
