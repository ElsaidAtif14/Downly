import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_navigation_item.dart';
import '../../../core/widgets/app_sidebar_layout.dart';
import 'dashboard_storage_summary.dart';
import 'dashboard_theme_toggle.dart';

class DashboardSidebar extends StatelessWidget {
  const DashboardSidebar({
    super.key,
    required this.onThemeToggle,
    required this.onOpenDownloads,
    required this.onOpenQueue,
    required this.onOpenHistory,
    required this.onOpenPlaylists,
    required this.onOpenSettings,
    required this.onUnavailableDestination,
  });

  final VoidCallback onThemeToggle;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenPlaylists;
  final VoidCallback onOpenSettings;
  final ValueChanged<String> onUnavailableDestination;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 240,
      height: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.outlineVariant)),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: AppSidebarLayout(
        header: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.coralRed,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.download_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Downly', style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    'Your media. Your way.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
        navigation: [
          AppNavigationItem(
            icon: Icons.home_outlined,
            label: 'Home',
            selected: true,
          ),
          AppNavigationItem(
            icon: Icons.download_outlined,
            label: 'Downloads',
            badge: '2',
            onTap: onOpenDownloads,
          ),
          AppNavigationItem(
            icon: Icons.queue_music,
            label: 'Queue',
            badge: '3',
            onTap: onOpenQueue,
          ),
          AppNavigationItem(
            icon: Icons.playlist_play,
            label: 'Playlists',
            onTap: onOpenPlaylists,
          ),
          AppNavigationItem(
            icon: Icons.history,
            label: 'History',
            onTap: onOpenHistory,
          ),
          AppNavigationItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: onOpenSettings,
          ),
        ],
        footer: [
          DashboardStorageAndEngineSummary(),
          const SizedBox(height: AppSpacing.md),
          DashboardThemeToggle(isDark: isDark, onPressed: onThemeToggle),
        ],
      ),
    );
  }
}
