import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/downly_brand_mark.dart';

class WelcomeVisual extends StatelessWidget {
  const WelcomeVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.xl);
    final borderColor = isDark ? colors.outlineVariant : colors.outline;
    final artwork = isDark
        ? 'assets/images/onboarding_welcome_3d_dark.jpg'
        : 'assets/images/onboarding_welcome_3d_light.jpg';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: AppShadows.xxl(theme.brightness),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: borderColor),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: ColoredBox(
              color: colors.surface,
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.asset(
                  artwork,
                  fit: BoxFit.cover,
                  semanticLabel: 'Layered 3D glass media planes and precision audio cylinder',
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: -12,
          left: AppSpacing.md,
          child: _FloatingBrandBadge(borderColor: colors.outline),
        ),
        Positioned(
          right: AppSpacing.md,
          bottom: -12,
          child: _FormatPill(borderColor: colors.outline),
        ),
      ],
    );
  }
}

class _FloatingBrandBadge extends StatelessWidget {
  const _FloatingBrandBadge({required this.borderColor});

  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.lg);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.lg(theme.brightness),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: .90),
              borderRadius: radius,
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const DownlyBrandBadge(
                  size: 28,
                  radius: AppRadius.standard,
                  markSize: 16,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Downly',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FormatPill extends StatelessWidget {
  const _FormatPill({required this.borderColor});

  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.lg);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.lg(theme.brightness),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainer.withValues(alpha: .95),
              borderRadius: radius,
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.indigo,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '4K · FLAC · Playlists',
                  style: AppTextStyles.monoSmall.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
