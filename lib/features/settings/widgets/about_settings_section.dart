import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../settings_sample_data.dart';
import 'settings_section_card.dart';

class AboutSettingsSection extends StatelessWidget {
  const AboutSettingsSection({
    super.key,
    required this.onLicenses,
    required this.onGitHub,
    required this.onCheckUpdates,
  });

  final VoidCallback onLicenses;
  final VoidCallback onGitHub;
  final VoidCallback onCheckUpdates;

  @override
  Widget build(BuildContext context) => SettingsSectionCard(
    title: 'About',
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.md,
        children: [
          SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  SettingsSampleData.appVersion,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Flutter Linux & Windows · Open-source media utility',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                onPressed: onLicenses,
                child: const Text('Licenses'),
              ),
              OutlinedButton(onPressed: onGitHub, child: const Text('GitHub')),
              FilledButton(
                onPressed: onCheckUpdates,
                child: const Text('Check updates'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
