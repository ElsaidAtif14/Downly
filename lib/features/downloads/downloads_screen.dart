import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/surface_card.dart';
import 'downloads_sample_data.dart';
import 'widgets/download_item_card.dart';
import 'widgets/downloads_empty_state.dart';
import 'widgets/downloads_filter_bar.dart';
import 'widgets/downloads_header.dart';
import 'widgets/downloads_sidebar.dart';
import 'widgets/downloads_table_header.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({
    super.key,
    required this.onOpenHome,
    required this.onOpenQueue,
    required this.onOpenHistory,
    required this.onOpenPlaylists,
    required this.onOpenSettings,
    required this.onThemeToggle,
  });

  final VoidCallback onOpenHome;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenPlaylists;
  final VoidCallback onOpenSettings;
  final VoidCallback onThemeToggle;

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  final TextEditingController _searchController = TextEditingController();
  DownloadStatus? _selectedStatus;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          DownloadsSidebar(
            onOpenHome: widget.onOpenHome,
            onOpenQueue: widget.onOpenQueue,
            onOpenHistory: widget.onOpenHistory,
            onOpenPlaylists: widget.onOpenPlaylists,
            onOpenSettings: widget.onOpenSettings,
            onThemeToggle: widget.onThemeToggle,
            onUnavailable: _showUnavailable,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1152),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: _buildContent(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final visibleItems = DownloadsSampleData.items.where((item) {
      final matchesStatus =
          _selectedStatus == null || item.status == _selectedStatus;
      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.format.toLowerCase().contains(query) ||
          item.amount.toLowerCase().contains(query);
      return matchesStatus && matchesSearch;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DownloadsHeader(
          onPauseAll: () => _showUnavailable('Pause all'),
          onAddUrl: widget.onOpenHome,
        ),
        const SizedBox(height: AppSpacing.xl),
        DownloadsFilterBar(
          selectedStatus: _selectedStatus,
          searchController: _searchController,
          onStatusSelected: (status) =>
              setState(() => _selectedStatus = status),
          onSearchChanged: (query) => setState(() => _searchQuery = query),
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildTable(visibleItems),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Sample download activity · actions are not connected',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildTable(List<DownloadItemData> items) {
    return LayoutBuilder(
      builder: (context, constraints) => SurfaceCard(
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: constraints.maxWidth < DownloadsTableHeader.minWidth
                  ? DownloadsTableHeader.minWidth
                  : constraints.maxWidth,
              child: Column(
                children: [
                  const DownloadsTableHeader(),
                  if (items.isEmpty)
                    DownloadsEmptyState(onClearFilters: _clearFilters)
                  else
                    for (final item in items)
                      DownloadItemCard(
                        item: item,
                        onSampleAction: _showUnavailable,
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _selectedStatus = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _showUnavailable(String action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$action is a sample control. No real download state changed.',
          ),
        ),
      );
  }
}
