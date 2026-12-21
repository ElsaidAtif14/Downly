import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class OnboardingProgressHeader extends StatelessWidget {
  const OnboardingProgressHeader({
    super.key,
    required this.stepIndex,
    required this.onSkip,
    required this.busy,
  });

  final int stepIndex;
  final VoidCallback onSkip;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final stepNumber = stepIndex + 1;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Semantics(
            container: true,
            label: 'Onboarding step $stepNumber of 4',
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0; index < 4; index++) ...[
                    if (index > 0) const SizedBox(width: AppSpacing.xs),
                    _ProgressSegment(
                      state: index == stepIndex
                          ? _SegmentState.current
                          : index < stepIndex
                          ? _SegmentState.complete
                          : _SegmentState.upcoming,
                      outlineColor: colors.outline,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Spacer(),
          if (stepIndex == 3) ...[
            Text(
              '4 of 4',
              style: AppTextStyles.monoSmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          TextButton(
            onPressed: busy ? null : onSkip,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: colors.onSurfaceVariant,
              disabledForegroundColor: colors.onSurfaceVariant.withValues(
                alpha: .5,
              ),
              textStyle: AppTextStyles.labelLarge,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: const Text('Skip'),
          ),
        ],
      ),
    );
  }
}

enum _SegmentState { current, complete, upcoming }

class _ProgressSegment extends StatelessWidget {
  const _ProgressSegment({required this.state, required this.outlineColor});

  final _SegmentState state;
  final Color outlineColor;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _SegmentState.current => AppColors.coralRed,
      _SegmentState.complete => AppColors.indigo,
      _SegmentState.upcoming => outlineColor,
    };
    return Container(
      width: state == _SegmentState.current ? 32 : 14,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
    );
  }
}
