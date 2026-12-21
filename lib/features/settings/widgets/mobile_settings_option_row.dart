import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class MobileSettingsOptionRow extends StatelessWidget {
  const MobileSettingsOptionRow({
    super.key,
    required this.title,
    required this.value,
    this.onTap,
    this.leading,
    this.trailing,
    this.monoValue = false,
  });

  final String title;
  final String value;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool monoValue;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (monoValue
                                  ? Theme.of(context).textTheme.labelSmall
                                  : Theme.of(context).textTheme.bodySmall)
                              ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              trailing ??
                  Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
