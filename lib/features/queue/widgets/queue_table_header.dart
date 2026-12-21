import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class QueueTableHeader extends StatelessWidget {
  const QueueTableHeader({super.key});

  static const minWidth = 1165.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: const Row(
        children: [
          _QueueHeaderCell('Order', 80),
          _QueueHeaderCell('Media', 280),
          _QueueHeaderCell('Quality & Format', 205),
          _QueueHeaderCell('Est. Size', 125),
          _QueueHeaderCell('Priority', 120),
          _QueueHeaderCell('Status', 155),
          _QueueHeaderCell('Actions', 200, alignEnd: true),
        ],
      ),
    );
  }
}

class _QueueHeaderCell extends StatelessWidget {
  const _QueueHeaderCell(this.label, this.width, {this.alignEnd = false});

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
