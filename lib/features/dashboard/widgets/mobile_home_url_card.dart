import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/mobile_icon_button.dart';
import '../../../core/widgets/surface_card.dart';

class MobileHomeUrlCard extends StatelessWidget {
  const MobileHomeUrlCard({
    super.key,
    required this.controller,
    required this.hasUrl,
    required this.onUrlChanged,
    required this.onClear,
    required this.onPaste,
    required this.onAnalyze,
  });

  final TextEditingController controller;
  final bool hasUrl;
  final ValueChanged<String> onUrlChanged;
  final VoidCallback onClear;
  final VoidCallback onPaste;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'What would you like to download?',
          style: Theme.of(context).textTheme.displayLarge
              ?.copyWith(fontSize: 28, height: 34 / 28, letterSpacing: -0.25),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Enter a media link. URL analysis and downloads are not connected yet.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        SurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                onChanged: onUrlChanged,
                decoration: InputDecoration(
                  hintText: 'Paste video, audio, or playlist URL...',
                  prefixIcon: const Icon(Icons.link, size: 20),
                  suffixIconConstraints: const BoxConstraints(minHeight: 48),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasUrl)
                        MobileIconButton(
                          tooltip: 'Clear URL',
                          onPressed: onClear,
                          icon: Icons.close,
                          iconSize: 18,
                          visualSize: 36,
                          foregroundColor: colors.onSurfaceVariant,
                        ),
                      TextButton(
                        onPressed: onPaste,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                        ),
                        child: const Text('Paste'),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ),
                  filled: true,
                  fillColor: colors.surfaceContainerHighest,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: hasUrl ? onAnalyze : null,
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('Analyze URL'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
