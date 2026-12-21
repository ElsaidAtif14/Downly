import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'dashboard_sample_data.dart';
import 'widgets/add_download_card.dart';
import 'widgets/dashboard_download_card.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/dashboard_metric_card.dart';
import 'widgets/dashboard_recent_activity_row.dart';
import 'widgets/dashboard_section_heading.dart';
import 'widgets/dashboard_sidebar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onThemeToggle,
    required this.onOpenSampleDetails,
    required this.onOpenDownloads,
    required this.onOpenQueue,
    required this.onOpenHistory,
    required this.onOpenPlaylists,
    required this.onOpenSettings,
  });

  final VoidCallback onThemeToggle;
  final VoidCallback onOpenSampleDetails;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenPlaylists;
  final VoidCallback onOpenSettings;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: DashboardSampleData.initialUrl,
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          DashboardSidebar(
            onThemeToggle: widget.onThemeToggle,
            onOpenDownloads: widget.onOpenDownloads,
            onOpenQueue: widget.onOpenQueue,
            onOpenHistory: widget.onOpenHistory,
            onOpenPlaylists: widget.onOpenPlaylists,
            onOpenSettings: widget.onOpenSettings,
            onUnavailableDestination: _showUnavailable,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1152),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: _buildContent(context, constraints.maxWidth),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, double width) {
    final isCompact = width < 760;
    final isSingleDownloadColumn = width < 900;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardHeader(onQuickSettings: widget.onOpenSettings),
        const SizedBox(height: AppSpacing.xl),
        AddDownloadCard(
          controller: _urlController,
          isCompact: isCompact,
          onUnavailableAction: _showUnavailable,
          onOpenSampleDetails: widget.onOpenSampleDetails,
        ),
        const SizedBox(height: AppSpacing.xl),
        _buildMetricCards(isCompact),
        const SizedBox(height: AppSpacing.xl),
        _buildActiveDownloads(isSingleDownloadColumn),
        const SizedBox(height: AppSpacing.xl),
        _buildRecentActivity(),
      ],
    );
  }

  Widget _buildMetricCards(bool isCompact) {
    if (isCompact) {
      return Column(
        children: [
          for (final metric in DashboardSampleData.metrics) ...[
            DashboardMetricCard(metric: metric),
            if (metric != DashboardSampleData.metrics.last)
              const SizedBox(height: AppSpacing.md),
          ],
        ],
      );
    }
    return Row(
      children: [
        for (
          var index = 0;
          index < DashboardSampleData.metrics.length;
          index++
        ) ...[
          if (index > 0) const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: DashboardMetricCard(
              metric: DashboardSampleData.metrics[index],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActiveDownloads(bool isSingleColumn) {
    final cards = DashboardSampleData.activeDownloads
        .map(
          (download) => DashboardDownloadCard(
            download: download,
            onPause: () => _showUnavailable('Pause download'),
            onCancel: () => _showUnavailable('Cancel download'),
          ),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardSectionHeading(
          title: 'Active downloads',
          trailing: TextButton(
            onPressed: widget.onOpenDownloads,
            child: const Text('View all downloads'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (isSingleColumn)
          Column(
            children: [
              cards[0],
              const SizedBox(height: AppSpacing.lg),
              cards[1],
            ],
          )
        else
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: cards[1]),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Sample progress only · pause and cancel controls are not connected.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildRecentActivity() {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardSectionHeading(
          title: 'Recent activity',
          trailing: TextButton(
            onPressed: widget.onOpenHistory,
            child: const Text('Open history'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            children: [
              for (
                var index = 0;
                index < DashboardSampleData.recentActivity.length;
                index++
              ) ...[
                DashboardRecentActivityRow(
                  activity: DashboardSampleData.recentActivity[index],
                  onOpenFolder: () =>
                      _showUnavailable('Open containing folder'),
                ),
                if (index < DashboardSampleData.recentActivity.length - 1)
                  Divider(
                    height: 1,
                    indent: AppSpacing.lg,
                    endIndent: AppSpacing.lg,
                    color: colors.outlineVariant,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showUnavailable(String action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$action is not connected yet.')));
  }
}
