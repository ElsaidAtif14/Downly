import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class AddDownloadCard extends StatelessWidget {
  const AddDownloadCard({
    super.key,
    required this.controller,
    required this.isCompact,
    required this.onUnavailableAction,
    required this.onOpenSampleDetails,
  });

  final TextEditingController controller;
  final bool isCompact;
  final ValueChanged<String> onUnavailableAction;
  final VoidCallback onOpenSampleDetails;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final field = TextField(
      controller: controller,
      style: AppTextStyles.monoMedium.copyWith(color: colors.onSurface),
      decoration: InputDecoration(
        hintText: 'Paste video, audio, or playlist URL...',
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: colors.onSurfaceVariant,
        ),
        prefixIcon: Icon(Icons.link, color: colors.onSurfaceVariant),
        filled: true,
        fillColor: colors.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
    );

    final actions = [
      OutlinedButton.icon(
        onPressed: () => onUnavailableAction('Paste URL'),
        icon: const Icon(Icons.content_paste, size: 18),
        label: const Text('Paste'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      FilledButton.icon(
        onPressed: onOpenSampleDetails,
        icon: const Icon(Icons.search, size: 18),
        label: const Text('Analyze URL'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        ),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isCompact) ...[
            field,
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: actions[0]),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: actions[1]),
              ],
            ),
          ] else
            Row(
              children: [
                Expanded(child: field),
                const SizedBox(width: AppSpacing.md),
                actions[0],
                const SizedBox(width: AppSpacing.md),
                actions[1],
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                'Preview sample media details. URL analysis and downloads are not connected.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              Text(
                'Sample controls only',
                style: AppTextStyles.monoSmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
