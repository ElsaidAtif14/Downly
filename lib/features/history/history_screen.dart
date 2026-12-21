import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/surface_card.dart';
import 'history_sample_data.dart';
import 'widgets/history_empty_state.dart';
import 'widgets/history_filter_bar.dart';
import 'widgets/history_header.dart';
import 'widgets/history_item_card.dart';
import 'widgets/history_sidebar.dart';
import 'widgets/history_table_header.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.onOpenHome,
    required this.onOpenDownloads,
    required this.onOpenQueue,
    required this.onOpenPlaylists,
    required this.onOpenSettings,
    required this.onThemeToggle,
  });

  final VoidCallback onOpenHome;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenPlaylists;
  final VoidCallback onOpenSettings;
  final VoidCallback onThemeToggle;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<HistoryRecordData> _records = HistorySampleData.records;
  HistoryDateRange _dateRange = HistoryDateRange.last7Days;
  HistoryStatus? _status;
  HistoryMediaType? _mediaType;
  String _searchQuery = '';
  int _entryCount = HistorySampleData.initialEntryCount;
  double _totalGigabytes = HistorySampleData.initialTotalGigabytes;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredRecords = _filteredRecords;
    final summary =
        '$_entryCount saved ${_entryCount == 1 ? 'entry' : 'entries'} · '
        '${_totalGigabytes.toStringAsFixed(1)} GB total downloaded';

    return Scaffold(
      body: Row(
        children: [
          HistorySidebar(
            onOpenHome: widget.onOpenHome,
            onOpenDownloads: widget.onOpenDownloads,
            onOpenQueue: widget.onOpenQueue,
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
                    child: _buildContent(summary, filteredRecords),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<HistoryRecordData> get _filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    return _records.where((record) {
      final matchesSearch =
          query.isEmpty ||
          record.title.toLowerCase().contains(query) ||
          record.source.toLowerCase().contains(query) ||
          record.format.toLowerCase().contains(query);
      final matchesDate = switch (_dateRange) {
        HistoryDateRange.last7Days => record.daysAgo <= 7,
        HistoryDateRange.last30Days => record.daysAgo <= 30,
        HistoryDateRange.allTime => true,
      };
      final matchesStatus = _status == null || record.status == _status;
      final matchesMediaType =
          _mediaType == null || record.mediaType == _mediaType;
      return matchesSearch && matchesDate && matchesStatus && matchesMediaType;
    }).toList();
  }

  Widget _buildContent(String summary, List<HistoryRecordData> visibleRecords) {
    final isFiltered = _records.isNotEmpty && visibleRecords.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HistoryHeader(summary: summary, onClear: _confirmClearHistory),
        const SizedBox(height: AppSpacing.xl),
        HistoryFilterBar(
          searchController: _searchController,
          dateRange: _dateRange,
          status: _status,
          mediaType: _mediaType,
          onSearchChanged: (query) => setState(() => _searchQuery = query),
          onDateRangeChanged: (range) => setState(() => _dateRange = range),
          onStatusChanged: (status) => setState(() => _status = status),
          onMediaTypeChanged: (type) => setState(() => _mediaType = type),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (visibleRecords.isEmpty)
          HistoryEmptyState(
            isFiltered: isFiltered,
            onReset: _clearFilters,
            onAddMedia: widget.onOpenHome,
          )
        else
          _buildTable(visibleRecords),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Sample history only · actions are not connected to files or storage',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildTable(List<HistoryRecordData> records) => LayoutBuilder(
    builder: (context, constraints) => SurfaceCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: constraints.maxWidth < HistoryTableHeader.minWidth
                ? HistoryTableHeader.minWidth
                : constraints.maxWidth,
            child: Column(
              children: [
                const HistoryTableHeader(),
                for (final record in records)
                  HistoryItemCard(
                    record: record,
                    onAction: (action) => _showUnavailable(action),
                    onRemove: () => _removeRecord(record),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _confirmClearHistory() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text(
          'This clears the local sample history shown here. No persistent history will be changed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
    if (shouldClear != true || !mounted) return;
    setState(() {
      _records = [];
      _entryCount = 0;
      _totalGigabytes = 0;
      _clearFilterValues();
    });
    _showUnavailable('Sample history cleared');
  }

  void _removeRecord(HistoryRecordData record) {
    setState(() {
      _records = _records.where((entry) => entry != record).toList();
      if (_entryCount > 0) _entryCount--;
      _totalGigabytes = (_totalGigabytes - record.sizeInGigabytes)
          .clamp(0, double.infinity)
          .toDouble();
    });
    _showUnavailable('Entry removed from sample history');
  }

  void _clearFilters() {
    setState(_clearFilterValues);
  }

  void _clearFilterValues() {
    _searchController.clear();
    _searchQuery = '';
    _dateRange = HistoryDateRange.last7Days;
    _status = null;
    _mediaType = null;
  }

  void _showUnavailable(String action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$action is a sample action. No persistent history changed.',
          ),
        ),
      );
  }
}
