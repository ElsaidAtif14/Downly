import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../settings_sample_data.dart';
import 'settings_dropdown_field.dart';
import 'settings_option.dart';
import 'settings_section_card.dart';

class DownloadSettingsSection extends StatelessWidget {
  const DownloadSettingsSection({
    super.key,
    required this.quality,
    required this.onQualityChanged,
    required this.videoFormat,
    required this.onVideoFormatChanged,
    required this.audioFormat,
    required this.onAudioFormatChanged,
    required this.concurrency,
    required this.onConcurrencyChanged,
    required this.autoStart,
    required this.onAutoStartChanged,
    required this.onBrowse,
  });

  final String quality;
  final ValueChanged<String> onQualityChanged;
  final String videoFormat;
  final ValueChanged<String> onVideoFormatChanged;
  final String audioFormat;
  final ValueChanged<String> onAudioFormatChanged;
  final String concurrency;
  final ValueChanged<String> onConcurrencyChanged;
  final bool autoStart;
  final ValueChanged<bool> onAutoStartChanged;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) => SettingsSectionCard(
    title: 'Downloads',
    child: Column(
      children: [
        SettingsOption(
          title: 'Default download directory',
          description: SettingsSampleData.downloadDirectory,
          control: OutlinedButton.icon(
            onPressed: onBrowse,
            icon: const Icon(Icons.folder_open, size: 18),
            label: const Text('Browse'),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SettingsDropdownField(
                      label: 'Default video quality',
                      value: quality,
                      options: SettingsSampleData.qualities,
                      onChanged: onQualityChanged,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: SettingsDropdownField(
                      label: 'Default video format',
                      value: videoFormat,
                      options: SettingsSampleData.videoFormats,
                      onChanged: onVideoFormatChanged,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: SettingsDropdownField(
                      label: 'Default audio format',
                      value: audioFormat,
                      options: SettingsSampleData.audioFormats,
                      onChanged: onAudioFormatChanged,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: SettingsDropdownField(
                      label: 'Concurrent downloads limit',
                      value: concurrency,
                      options: SettingsSampleData.concurrency,
                      onChanged: onConcurrencyChanged,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'Automatically start queued downloads',
          description:
              'Begin the next queued item immediately when a slot frees up',
          control: Switch(value: autoStart, onChanged: onAutoStartChanged),
        ),
      ],
    ),
  );
}
