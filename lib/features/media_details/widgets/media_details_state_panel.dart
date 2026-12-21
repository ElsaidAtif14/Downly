import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../media_details_sample_data.dart';

class MediaDetailsStatePanel extends StatelessWidget {
  const MediaDetailsStatePanel({super.key, required this.state});
  final MediaDetailsState state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, title, message) = switch (state) {
      MediaDetailsState.loading => (
        null,
        'Loading media details',
        'The sample media details are being prepared.',
      ),
      MediaDetailsState.unavailable => (
        Icons.movie_outlined,
        'Media unavailable',
        'A preview is not available for this media.',
      ),
      MediaDetailsState.error => (
        Icons.error_outline,
        'Could not show media details',
        'The sample details could not be displayed. Try again later.',
      ),
      MediaDetailsState.ready => (null, '', ''),
    };
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.all(AppSpacing.xxl),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state == MediaDetailsState.loading)
              const CircularProgressIndicator()
            else
              Icon(icon, size: 36, color: colors.onSurfaceVariant),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
