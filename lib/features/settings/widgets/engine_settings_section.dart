import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import 'settings_option.dart';
import 'settings_section_card.dart';

class EngineSettingsSection extends StatelessWidget {
  const EngineSettingsSection({
    super.key,
    required this.automaticUpdates,
    required this.onAutomaticUpdatesChanged,
    required this.onCheckUpdates,
  });

  final bool automaticUpdates;
  final ValueChanged<bool> onAutomaticUpdatesChanged;
  final VoidCallback onCheckUpdates;

  @override
  Widget build(BuildContext context) => SettingsSectionCard(
    title: 'Engine',
    child: Column(
      children: [
        SettingsOption(
          title: 'yt-dlp extractor core',
          description: 'Not connected in this build',
          control: OutlinedButton(
            onPressed: onCheckUpdates,
            child: const Text('Check for updates'),
          ),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'FFmpeg muxer',
          description: 'Not configured in this build',
          control: const _EngineStatusBadge(label: 'Not connected'),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'Automatic engine updates',
          description: 'Keep yt-dlp extractors current in the background',
          control: Switch(
            value: automaticUpdates,
            onChanged: onAutomaticUpdatesChanged,
          ),
        ),
      ],
    ),
  );
}

class _EngineStatusBadge extends StatelessWidget {
  const _EngineStatusBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkWarningTint : AppColors.lightWarningTint,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: dark ? AppColors.darkWarning : AppColors.lightWarning,
        ),
      ),
    );
  }
}
