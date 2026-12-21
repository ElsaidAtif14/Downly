import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/surface_card.dart';
import '../media_details_sample_data.dart';

class QualityPresetsCard extends StatelessWidget {
  const QualityPresetsCard({
    super.key,
    required this.selected,
    required this.onSelected,
  });
  final String selected;
  final ValueChanged<String> onSelected;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quality presets',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final preset in MediaDetailsSampleData.presets)
                ChoiceChip(
                  label: Text(preset),
                  selected: selected == preset,
                  onSelected: (_) => onSelected(preset),
                  selectedColor: colors.primaryContainer,
                  side: BorderSide(
                    color: selected == preset ? colors.primary : colors.outline,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
