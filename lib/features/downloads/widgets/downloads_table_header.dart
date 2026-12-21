import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class DownloadsTableHeader extends StatelessWidget {
  const DownloadsTableHeader({super.key});

  static const minWidth = 1040.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: const Row(
        children: [
          _HeadingCell('Media', 280),
          _HeadingCell('Format', 130),
          _HeadingCell('Progress', 145),
          _HeadingCell('Speed / ETA', 170),
          _HeadingCell('Status', 145),
          _HeadingCell('Actions', 160, alignEnd: true),
        ],
      ),
    );
  }
}

class _HeadingCell extends StatelessWidget {
  const _HeadingCell(this.label, this.width, {this.alignEnd = false});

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
