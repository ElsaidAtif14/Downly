import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_navigation_item.dart';
import '../../../core/widgets/app_sidebar_layout.dart';

class PlaylistsSidebar extends StatelessWidget {
  const PlaylistsSidebar({
    super.key,
    required this.onOpenHome,
    required this.onOpenDownloads,
    required this.onOpenQueue,
    required this.onOpenHistory,
    required this.onThemeToggle,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenHome;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenHistory;
  final VoidCallback onThemeToggle;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 240,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.outlineVariant)),
      ),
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
              child: const Icon(Icons.download_rounded, color: Colors.white),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Downly', style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    'Your media. Your way.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
            onTap: onOpenHome,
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
          const AppNavigationItem(
            icon: Icons.playlist_play,
            label: 'Playlists',
            selected: true,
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
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                _InfoRow(label: 'Storage saved', value: '48.2 GB'),
                const SizedBox(height: AppSpacing.sm),
                _InfoRow(
                  label: 'Engine',
                  value: 'not connected',
                  valueColor: dark
                      ? AppColors.darkWarning
                      : AppColors.lightWarning,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onThemeToggle,
            icon: Icon(dark ? Icons.light_mode : Icons.dark_mode, size: 18),
            label: const Text('Appearance'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
      const SizedBox(width: AppSpacing.xs),
      Flexible(
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: valueColor ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    ],
  );
}
