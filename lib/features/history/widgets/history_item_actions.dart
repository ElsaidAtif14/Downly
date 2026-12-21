import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../history_sample_data.dart';

class HistoryItemActions extends StatelessWidget {
  const HistoryItemActions({
    super.key,
    required this.status,
    required this.onAction,
  });

  final HistoryStatus status;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final labels = status == HistoryStatus.completed
        ? const [
            'Open file',
            'Open containing folder',
            'Download again',
            'Remove entry',
          ]
        : const ['Download again', 'Remove entry'];
    final icons = status == HistoryStatus.completed
        ? const [
            Icons.play_circle_outline,
            Icons.folder_open,
            Icons.refresh,
            Icons.delete_outline,
          ]
        : const [Icons.refresh, Icons.delete_outline];
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.xs,
      children: [
        for (var index = 0; index < labels.length; index++)
          IconButton(
            tooltip: labels[index],
            onPressed: () => onAction(labels[index]),
            icon: Icon(icons[index], size: 18),
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              foregroundColor: labels[index] == 'Remove entry'
                  ? colors.error
                  : colors.onSurface,
              backgroundColor: colors.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.standard),
              ),
            ),
          ),
      ],
    );
  }
}
