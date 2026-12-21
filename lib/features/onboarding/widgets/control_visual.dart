import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class ControlVisual extends StatelessWidget {
  const ControlVisual({super.key});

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
            angle: -1 * math.pi / 180,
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
        const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DownloadCard(
              thumbnailAsset: 'assets/images/flutter-impeller.jpg',
              title: 'Flutter 3.24 Impeller Deep Dive',
              progressLabel: '312 / 486 MB · 64%',
              progress: 2 / 3,
              progressColor: AppColors.coralRed,
              showSpeed: true,
              shadow: _DownloadShadow.xxl,
            ),
            SizedBox(height: AppSpacing.md),
            _DownloadCard(
              thumbnailAsset: 'assets/images/dolomites-dawn.jpg',
              title: 'Dolomites Dawn (4K)',
              progressLabel: '540 MB / 1.42 GB · 38%',
              progress: 2 / 5,
              progressColor: AppColors.indigo,
              showSpeed: false,
              shadow: _DownloadShadow.xl,
            ),
            SizedBox(height: AppSpacing.md),
            _QueuedCard(),
          ],
        ),
      ],
    );
  }
}

enum _DownloadShadow { xl, xxl }

class _DownloadCard extends StatelessWidget {
  const _DownloadCard({
    required this.thumbnailAsset,
    required this.title,
    required this.progressLabel,
    required this.progress,
    required this.progressColor,
    required this.showSpeed,
    required this.shadow,
  });

  final String thumbnailAsset;
  final String title;
  final String progressLabel;
  final double progress;
  final Color progressColor;
  final bool showSpeed;
  final _DownloadShadow shadow;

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
        boxShadow: shadow == _DownloadShadow.xxl
            ? AppShadows.xxl(theme.brightness)
            : AppShadows.xl(theme.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.standard),
                child: SizedBox(
                  width: 64,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.asset(
                      thumbnailAsset,
                      fit: BoxFit.cover,
                      semanticLabel: title,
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
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      progressLabel,
                      style: AppTextStyles.monoSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.pause, size: 18, color: colors.onSurface),
              ),
            ],
          ),
          if (showSpeed) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '11.2 MB/s · 15s left',
                    style: AppTextStyles.monoSmall.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'MP4 · 1080p',
                  style: AppTextStyles.monoSmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _ProgressBar(progress: progress, color: progressColor),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 6,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
      ),
    );
  }
}

class _QueuedCard extends StatelessWidget {
  const _QueuedCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainer.withValues(alpha: .95),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: AppShadows.lg(theme.brightness),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    width: 48,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        'assets/images/lofi-beats.jpg',
                        fit: BoxFit.cover,
                        semanticLabel: 'Lofi Beats Coding',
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
                        'Lofi Beats Coding',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        'MP3 320k · 128 MB',
                        style: AppTextStyles.monoSmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.standard),
            ),
            child: Text(
              'Queued #1',
              style: AppTextStyles.monoSmall.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
