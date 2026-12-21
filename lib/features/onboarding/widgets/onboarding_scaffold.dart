import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/ambient_glow.dart';
import 'onboarding_primary_button.dart';
import 'onboarding_progress_header.dart';

/// Shared responsive shell for the four approved onboarding scenes.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.stepIndex,
    required this.visual,
    required this.headline,
    required this.body,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimaryPressed,
    required this.onSkip,
    this.busy = false,
  });

  final int stepIndex;
  final Widget visual;
  final String headline;
  final String body;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onSkip;
  final bool busy;

  static const _desktopMinWidth = 900.0;
  static const _desktopMinHeight = 600.0;
  static const _progressHeaderHeight = 44.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: _ambientGlows(constraints.maxHeight),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= _desktopMinWidth &&
                    constraints.maxHeight >= _desktopMinHeight) {
                  return _buildDesktopLayout(context, constraints);
                }
                return _buildMobileLayout(context, constraints);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, BoxConstraints constraints) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 430,
            minHeight: constraints.maxHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.xxl,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OnboardingProgressHeader(
                  stepIndex: stepIndex,
                  onSkip: onSkip,
                  busy: busy,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      visual,
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        headline,
                        style: AppTextStyles.displayLargeMobile.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        body,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                OnboardingPrimaryButton(
                  label: primaryLabel,
                  icon: primaryIcon,
                  onPressed: onPrimaryPressed,
                  busy: busy,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, BoxConstraints constraints) {
    final colors = Theme.of(context).colorScheme;
    final bodyMinHeight = math.max(
      0.0,
      constraints.maxHeight -
          AppSpacing.xxl * 2 -
          _progressHeaderHeight -
          AppSpacing.xxxl,
    );
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxxl,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OnboardingProgressHeader(
                  stepIndex: stepIndex,
                  onSkip: onSkip,
                  busy: busy,
                ),
                const SizedBox(height: AppSpacing.xxxl),
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: bodyMinHeight),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Align(
                          alignment: Alignment.center,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: visual,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxxl),
                      Expanded(
                        flex: 4,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  headline,
                                  style: AppTextStyles.displayLarge.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  body,
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxl),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 320,
                                  ),
                                  child: OnboardingPrimaryButton(
                                    label: primaryLabel,
                                    icon: primaryIcon,
                                    onPressed: onPrimaryPressed,
                                    busy: busy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _ambientGlows(double viewportHeight) {
    return switch (stepIndex) {
      0 => [
        AmbientGlow(
          color: AppColors.coralRed.withValues(alpha: .12),
          size: 256,
          top: -80,
          right: 0,
        ),
        AmbientGlow(
          color: AppColors.indigo.withValues(alpha: .15),
          size: 256,
          top: viewportHeight / 3,
          left: -80,
        ),
      ],
      1 => [
        AmbientGlow(
          color: AppColors.indigo.withValues(alpha: .15),
          size: 256,
          top: 48,
          right: -64,
        ),
        AmbientGlow(
          color: AppColors.coralRed.withValues(alpha: .12),
          size: 224,
          bottom: 128,
          left: -64,
        ),
      ],
      2 => [
        AmbientGlow(
          color: AppColors.coralRed.withValues(alpha: .12),
          size: 256,
          top: 64,
          left: -80,
        ),
        AmbientGlow(
          color: AppColors.indigo.withValues(alpha: .15),
          size: 256,
          bottom: 112,
          right: -80,
        ),
      ],
      _ => [
        AmbientGlow(
          color: AppColors.coralRed.withValues(alpha: .12),
          size: 256,
          top: -80,
          right: -64,
        ),
        AmbientGlow(
          color: AppColors.indigo.withValues(alpha: .15),
          size: 256,
          bottom: 96,
          left: -64,
        ),
      ],
    };
  }
}
