import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../settings_sample_data.dart';
import 'settings_dropdown_field.dart';
import 'settings_option.dart';
import 'settings_section_card.dart';

class AudioSubtitlesSettingsSection extends StatelessWidget {
  const AudioSubtitlesSettingsSection({
    super.key,
    required this.audioLanguage,
    required this.onAudioLanguageChanged,
    required this.subtitleLanguage,
    required this.onSubtitleLanguageChanged,
    required this.autoSubtitles,
    required this.onAutoSubtitlesChanged,
    required this.embedMetadata,
    required this.onEmbedMetadataChanged,
  });

  final String audioLanguage;
  final ValueChanged<String> onAudioLanguageChanged;
  final String subtitleLanguage;
  final ValueChanged<String> onSubtitleLanguageChanged;
  final bool autoSubtitles;
  final ValueChanged<bool> onAutoSubtitlesChanged;
  final bool embedMetadata;
  final ValueChanged<bool> onEmbedMetadataChanged;

  @override
  Widget build(BuildContext context) => SettingsSectionCard(
    title: 'Audio & Subtitles',
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: SettingsDropdownField(
                  label: 'Preferred audio language',
                  value: audioLanguage,
                  options: SettingsSampleData.audioLanguages,
                  onChanged: onAudioLanguageChanged,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: SettingsDropdownField(
                  label: 'Preferred subtitle language',
                  value: subtitleLanguage,
                  options: SettingsSampleData.subtitleLanguages,
                  onChanged: onSubtitleLanguageChanged,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'Automatically download subtitles',
          description: 'Fetch matching subtitle tracks whenever available',
          control: Switch(
            value: autoSubtitles,
            onChanged: onAutoSubtitlesChanged,
          ),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'Embed subtitles & metadata',
          description: 'Mux subtitles, cover thumbnails, and chapter markers into output files',
          control: Switch(
            value: embedMetadata,
            onChanged: onEmbedMetadataChanged,
          ),
        ),
      ],
    ),
  );
}
