import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../settings_sample_data.dart';
import 'settings_dropdown_field.dart';
import 'settings_option.dart';
import 'settings_section_card.dart';

class AdvancedSettingsSection extends StatelessWidget {
  const AdvancedSettingsSection({
    super.key,
    required this.proxyController,
    required this.retries,
    required this.onRetriesChanged,
    required this.onClearCache,
  });

  final TextEditingController proxyController;
  final String retries;
  final ValueChanged<String> onRetriesChanged;
  final VoidCallback onClearCache;

  @override
  Widget build(BuildContext context) => SettingsSectionCard(
    title: 'Advanced',
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Proxy configuration',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: proxyController,
                      decoration: const InputDecoration(
                        hintText: 'socks5://127.0.0.1:1080 (Direct if empty)',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: SettingsDropdownField(
                  label: 'Network retries & timeout',
                  value: retries,
                  options: SettingsSampleData.retries,
                  onChanged: onRetriesChanged,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'Temporary files & cache',
          description: SettingsSampleData.cacheDirectory,
          control: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: onClearCache,
            child: const Text('Clear cache'),
          ),
        ),
      ],
    ),
  );
}
