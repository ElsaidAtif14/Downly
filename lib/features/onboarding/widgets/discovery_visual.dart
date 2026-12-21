import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class DiscoveryVisual extends StatelessWidget {
  const DiscoveryVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -AppSpacing.sm,
          right: -AppSpacing.sm,
          top: -12,
          bottom: 12,
          child: Transform.rotate(
            angle: -2 * math.pi / 180,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.indigo.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(
                  color: AppColors.indigo.withValues(alpha: .25),
                ),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _UrlCard(),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Center(
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.indigo.withValues(alpha: .40),
                    ),
                    boxShadow: AppShadows.md(theme.brightness),
                  ),
                  child: Icon(
                    Icons.arrow_downward,
                    size: 18,
                    color: colors.secondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const _PreviewCard(),
          ],
        ),
      ],
    );
  }
}

class _UrlCard extends StatelessWidget {
  const _UrlCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.xl(theme.brightness),
      ),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Row(
          children: [
            const Icon(Icons.link, size: 18, color: AppColors.coralRed),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'https://media.stream/watch?v=impeller',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.monoSmall.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.standard),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Text(
                'Paste',
                style: AppTextStyles.labelSmall.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.xxl(theme.brightness),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/flutter-impeller.jpg',
                      fit: BoxFit.cover,
                      semanticLabel:
                          'Flutter 3.24 Impeller Deep Dive thumbnail',
                    ),
                    Positioned(
                      right: 4,
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkBackground.withValues(
                            alpha: .85,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          '18:42',
                          style: AppTextStyles.monoSmall.copyWith(
                            fontSize: 10,
                            height: 1.2,
                            color: AppColors.darkOnSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flutter 3.24 Impeller Deep Dive',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Flutter Dev · 4K HDR',
                  style: AppTextStyles.monoSmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _FormatChip(
                      label: 'MP4',
                      backgroundColor: colors.secondaryContainer,
                      foregroundColor: colors.onSecondaryContainer,
                    ),
                    _FormatChip(
                      label: 'MKV',
                      backgroundColor: colors.surfaceContainer,
                      foregroundColor: colors.onSurfaceVariant,
                    ),
                    _FormatChip(
                      label: 'MP3',
                      backgroundColor: colors.surfaceContainer,
                      foregroundColor: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormatChip extends StatelessWidget {
  const _FormatChip({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.standard),
      ),
      child: Text(
        label,
        style: AppTextStyles.monoSmall.copyWith(
          fontSize: 11,
          height: 1.3,
          color: foregroundColor,
        ),
      ),
    );
  }
}
