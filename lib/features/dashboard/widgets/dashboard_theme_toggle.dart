import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class DashboardThemeToggle extends StatelessWidget {
  const DashboardThemeToggle({
    super.key,
    required this.isDark,
    required this.onPressed,
  });

  final bool isDark;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                Icon(
                  isDark ? Icons.light_mode : Icons.dark_mode,
                  size: 18,
                  color: colors.onSurface,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
