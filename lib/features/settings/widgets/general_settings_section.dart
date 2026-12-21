import 'package:material_ui/material_ui.dart';

import '../settings_sample_data.dart';
import 'settings_dropdown_field.dart';
import 'settings_option.dart';
import 'settings_section_card.dart';

class GeneralSettingsSection extends StatelessWidget {
  const GeneralSettingsSection({
    super.key,
    required this.language,
    required this.onLanguageChanged,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.launchOnStartup,
    required this.onLaunchChanged,
    required this.notifications,
    required this.onNotificationsChanged,
  });

  final String language;
  final ValueChanged<String> onLanguageChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool launchOnStartup;
  final ValueChanged<bool> onLaunchChanged;
  final bool notifications;
  final ValueChanged<bool> onNotificationsChanged;

  @override
  Widget build(BuildContext context) => SettingsSectionCard(
    title: 'General',
    child: Column(
      children: [
        SettingsOption(
          title: 'Application language',
          description:
              'Interface language for menus, labels, and notifications',
          control: SizedBox(
            width: 220,
            child: SettingsDropdownField(
              label: '',
              value: language,
              options: SettingsSampleData.languages,
              onChanged: onLanguageChanged,
            ),
          ),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'Theme',
          description: 'Choose System, Light, or Dark Charcoal appearance',
          control: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {themeMode},
            showSelectedIcon: false,
            onSelectionChanged: (modes) => onThemeModeChanged(modes.first),
          ),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'Launch on system startup',
          description:
              'Start Downly minimized in the system tray when logging in',
          control: Switch(value: launchOnStartup, onChanged: onLaunchChanged),
        ),
        const Divider(height: 1),
        SettingsOption(
          title: 'Desktop notifications',
          description: 'Show native alerts when downloads complete or fail',
          control: Switch(
            value: notifications,
            onChanged: onNotificationsChanged,
          ),
        ),
      ],
    ),
  );
}
