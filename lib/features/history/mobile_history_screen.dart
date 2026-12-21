import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../dashboard/widgets/mobile_bottom_navigation.dart';
import 'history_sample_data.dart';
import 'widgets/mobile_history_card.dart';

class MobileHistoryScreen extends StatefulWidget {
  const MobileHistoryScreen({
    super.key,
    required this.onOpenHome,
    required this.onOpenDownloads,
    this.onOpenSettings,
    this.onBack,
    this.handleSystemBack = true,
  });

  final VoidCallback onOpenHome;
  final VoidCallback onOpenDownloads;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onBack;
  final bool handleSystemBack;

  @override
  State<MobileHistoryScreen> createState() => _MobileHistoryScreenState();
}

class _MobileHistoryScreenState extends State<MobileHistoryScreen> {
  final _searchController = TextEditingController();
  List<HistoryRecordData> _records = HistorySampleData.records;
  String _query = '';
  HistoryDateRange _dateRange = HistoryDateRange.last7Days;
  HistoryStatus? _status;
  HistoryMediaType? _mediaType;
  String? _selectedTitle;
  int _entryCount = HistorySampleData.initialEntryCount;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final records = _filteredRecords;
    final groups = _groupRecords(records);
    final scaffold = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'History',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  Text(
                    '$_entryCount saved',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'History actions',
                    onSelected: (value) {
                      if (value == 'clear') _confirmClearHistory();
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'clear',
                        child: Text('Clear history'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  112,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            textInputAction: TextInputAction.search,
                            decoration: const InputDecoration(
                              hintText: 'Search history...',
                              prefixIcon: Icon(Icons.search),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton.filledTonal(
                          tooltip: 'Filter history',
                          onPressed: _showFilters,
                          icon: const Icon(Icons.tune),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _mediaChip('All', null),
                          _mediaChip('Video', HistoryMediaType.video),
                          _mediaChip('Audio', HistoryMediaType.audio),
                          _mediaChip('Playlists', HistoryMediaType.playlist),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (records.isEmpty)
                      _buildEmptyState(context)
                    else
                      for (final group in groups.entries) ...[
                        Text(
                          group.key,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (
                          var index = 0;
                          index < group.value.length;
                          index++
                        ) ...[
                          MobileHistoryCard(
                            record: group.value[index],
                            selected:
                                _selectedTitle == group.value[index].title,
                            onSelect: () => setState(
                              () => _selectedTitle = group.value[index].title,
                            ),
                            onOpen: () => _showItemMessage(
                              group.value[index],
                              open: true,
                            ),
                            onRetry: () => _showItemMessage(group.value[index]),
                          ),
                          if (index < group.value.length - 1)
                            const SizedBox(height: AppSpacing.md),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    Text(
                      'Sample history only · no local files or storage are connected',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: MobileBottomNavigation(
            selected: MobileHomeDestination.history,
            onSelected: (destination) {
              if (destination == MobileHomeDestination.history) return;
              if (destination == MobileHomeDestination.home) {
                widget.onOpenHome();
              } else if (destination == MobileHomeDestination.downloads) {
                widget.onOpenDownloads();
              } else {
                final callback = widget.onOpenSettings;
                if (callback != null) {
                  callback();
                } else {
                  _showMessage('Mobile Settings is not implemented yet.');
                }
              }
            },
          ),
        ),
      ),
    );
    if (!widget.handleSystemBack) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: scaffold,
    );
  }

  void _handleBack() => (widget.onBack ?? widget.onOpenHome)();

  Widget _mediaChip(String label, HistoryMediaType? type) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.sm),
    child: ChoiceChip(
      label: Text(label),
      selected: _mediaType == type,
      onSelected: (_) => setState(() => _mediaType = type),
      showCheckmark: false,
    ),
  );

  List<HistoryRecordData> get _filteredRecords {
    final query = _query.trim().toLowerCase();
    return _records.where((record) {
      final matchesQuery =
          query.isEmpty ||
          record.title.toLowerCase().contains(query) ||
          record.source.toLowerCase().contains(query) ||
          record.format.toLowerCase().contains(query);
      final matchesDate = switch (_dateRange) {
        HistoryDateRange.last7Days => record.daysAgo <= 7,
        HistoryDateRange.last30Days => record.daysAgo <= 30,
        HistoryDateRange.allTime => true,
      };
      return matchesQuery &&
          matchesDate &&
          (_status == null || record.status == _status) &&
          (_mediaType == null || record.mediaType == _mediaType);
    }).toList();
  }

  Map<String, List<HistoryRecordData>> _groupRecords(
    List<HistoryRecordData> records,
  ) {
    final groups = <String, List<HistoryRecordData>>{};
    for (final record in records) {
      final group = switch (record.daysAgo) {
        0 => 'Today',
        1 => 'Yesterday',
        _ => record.dateLabel,
      };
      groups.putIfAbsent(group, () => []).add(record);
    }
    return groups;
  }

  Widget _buildEmptyState(BuildContext context) {
    final filtered = _records.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Column(
        children: [
          Icon(
            filtered ? Icons.search_off : Icons.history,
            size: 42,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            filtered ? 'No matching history' : 'No history yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            filtered
                ? 'Try another search or adjust your filters.'
                : 'Sample history entries will appear here.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (filtered)
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Clear filters'),
            ),
        ],
      ),
    );
  }

  Future<void> _showFilters() async {
    var draftDate = _dateRange;
    var draftStatus = _status;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Filter history',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Date', style: Theme.of(context).textTheme.labelLarge),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    _dateChip(
                      '7 days',
                      HistoryDateRange.last7Days,
                      draftDate,
                      (value) => setSheetState(() => draftDate = value),
                    ),
                    _dateChip(
                      '30 days',
                      HistoryDateRange.last30Days,
                      draftDate,
                      (value) => setSheetState(() => draftDate = value),
                    ),
                    _dateChip(
                      'All time',
                      HistoryDateRange.allTime,
                      draftDate,
                      (value) => setSheetState(() => draftDate = value),
                    ),
                  ],
                ),
                Text('Status', style: Theme.of(context).textTheme.labelLarge),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    _statusChip(
                      'All',
                      null,
                      draftStatus,
                      (value) => setSheetState(() => draftStatus = value),
                    ),
                    _statusChip(
                      'Completed',
                      HistoryStatus.completed,
                      draftStatus,
                      (value) => setSheetState(() => draftStatus = value),
                    ),
                    _statusChip(
                      'Failed',
                      HistoryStatus.failed,
                      draftStatus,
                      (value) => setSheetState(() => draftStatus = value),
                    ),
                    _statusChip(
                      'Cancelled',
                      HistoryStatus.cancelled,
                      draftStatus,
                      (value) => setSheetState(() => draftStatus = value),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _dateRange = draftDate;
                      _status = draftStatus;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Show results'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusChip(
    String label,
    HistoryStatus? status,
    HistoryStatus? draft,
    ValueChanged<HistoryStatus?> onSelected,
  ) => ChoiceChip(
    label: Text(label),
    selected: draft == status,
    onSelected: (_) => onSelected(status),
    showCheckmark: false,
  );

  Widget _dateChip(
    String label,
    HistoryDateRange value,
    HistoryDateRange draft,
    ValueChanged<HistoryDateRange> onSelected,
  ) => ChoiceChip(
    label: Text(label),
    selected: value == draft,
    onSelected: (_) => onSelected(value),
    showCheckmark: false,
  );

  Future<void> _confirmClearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text(
          'This clears the sample history shown here. No persistent history will be changed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _records = [];
      _entryCount = 0;
      _clearFilterValues();
    });
    _showMessage('Sample history cleared. No persistent history changed.');
  }

  void _clearFilters() => setState(_clearFilterValues);

  void _clearFilterValues() {
    _searchController.clear();
    _query = '';
    _dateRange = HistoryDateRange.last7Days;
    _status = null;
    _mediaType = null;
  }

  void _showItemMessage(HistoryRecordData record, {bool open = false}) {
    setState(() => _selectedTitle = record.title);
    _showMessage(
      open
          ? 'Selected sample item. No local file was opened.'
          : 'Retry is a sample action. No download was started.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
