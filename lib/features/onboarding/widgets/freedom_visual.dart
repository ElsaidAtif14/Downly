import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class FreedomVisual extends StatelessWidget {
  const FreedomVisual({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -AppSpacing.sm,
          right: -AppSpacing.sm,
          top: -AppSpacing.sm,
          bottom: AppSpacing.sm,
          child: Transform.rotate(
            angle: 1 * math.pi / 180,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.coralRed.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(
                  color: AppColors.coralRed.withValues(alpha: .20),
                ),
              ),
            ),
          ),
        ),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OptionsCard(),
            SizedBox(height: AppSpacing.md),
            _AudioOptionsCard(),
          ],
        ),
      ],
    );
  }
}

class _OptionsCard extends StatelessWidget {
  const _OptionsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.xxl(theme.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      'Resolution',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '1080p · 60fps',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.monoSmall.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _OptionRow(
                options: const ['2160p', '1080p', '720p'],
                selectedIndex: 1,
                selectedBackground: colors.primary,
                selectedForeground: colors.onPrimary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Container',
                style: AppTextStyles.labelMedium.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _OptionRow(
                options: const ['MP4', 'MKV', 'MP3'],
                selectedIndex: 0,
                selectedBackground: AppColors.indigo,
                selectedForeground: Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.options,
    required this.selectedIndex,
    required this.selectedBackground,
    required this.selectedForeground,
  });

  final List<String> options;
  final int selectedIndex;
  final Color selectedBackground;
  final Color selectedForeground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        for (var index = 0; index < options.length; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: index == selectedIndex
                    ? selectedBackground
                    : colors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: index == selectedIndex
                    ? null
                    : Border.all(color: colors.outlineVariant),
                boxShadow: index == selectedIndex
                    ? AppShadows.md(theme.brightness)
                    : null,
              ),
              child: Text(
                options[index],
                maxLines: 1,
                style: AppTextStyles.monoSmall.copyWith(
                  color: index == selectedIndex
                      ? selectedForeground
                      : colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AudioOptionsCard extends StatelessWidget {
  const _AudioOptionsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainer.withValues(alpha: .95),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.xl(theme.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.graphic_eq, size: 18, color: colors.secondary),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          'Audio Track',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'AAC · 256 kbps',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.monoSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: colors.outlineVariant),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.subtitles,
                        size: 18,
                        color: AppColors.coralRed,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          'Subtitles',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            'English (CC)',
                            textAlign: TextAlign.right,
                            style: AppTextStyles.monoSmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          width: 36,
                          height: 20,
                          padding: const EdgeInsets.all(2),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: AppColors.coralRed,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
