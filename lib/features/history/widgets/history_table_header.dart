import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class HistoryTableHeader extends StatelessWidget {
  const HistoryTableHeader({super.key});

  static const minWidth = 1190.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: const Row(
        children: [
          _HistoryHeaderCell('Media', 280),
          _HistoryHeaderCell('Source', 130),
          _HistoryHeaderCell('Format', 170),
          _HistoryHeaderCell('Size', 120),
          _HistoryHeaderCell('Date', 160),
          _HistoryHeaderCell('Status', 130),
          _HistoryHeaderCell('Actions', 200, alignEnd: true),
        ],
      ),
    );
  }
}

class _HistoryHeaderCell extends StatelessWidget {
  const _HistoryHeaderCell(this.label, this.width, {this.alignEnd = false});

  final String label;
  final double width;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Text(
        label,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );
}
