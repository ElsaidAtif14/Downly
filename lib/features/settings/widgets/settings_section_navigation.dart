import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class SettingsSectionNavigation extends StatelessWidget {
  const SettingsSectionNavigation({
    super.key,
    required this.selectedSection,
    required this.onSelected,
    this.horizontal = false,
  });

  final String selectedSection;
  final ValueChanged<String> onSelected;
  final bool horizontal;

  static const sections = [
    'General',
    'Downloads',
    'Audio & Subtitles',
    'Engine',
    'Advanced',
    'About',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final links = [
      for (final section in sections)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Material(
            color: section == selectedSection
                ? colors.surfaceContainerHighest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: InkWell(
              onTap: () => onSelected(section),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                height: 42,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Text(
                      section,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: section == selectedSection
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    final content = horizontal
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: links),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: links,
          );
    return Container(
      width: horizontal ? null : 220,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: content,
    );
  }
}
