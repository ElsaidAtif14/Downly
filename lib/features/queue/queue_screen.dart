import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/surface_card.dart';
import 'queue_sample_data.dart';
import 'widgets/queue_controls.dart';
import 'widgets/queue_empty_state.dart';
import 'widgets/queue_filter_bar.dart';
import 'widgets/queue_header.dart';
import 'widgets/queue_item_card.dart';
import 'widgets/queue_paused_banner.dart';
import 'widgets/queue_sidebar.dart';
import 'widgets/queue_table_header.dart';

class QueueScreen extends StatefulWidget {
  const QueueScreen({
    super.key,
    required this.onOpenHome,
    required this.onOpenDownloads,
    required this.onOpenHistory,
    required this.onOpenPlaylists,
    required this.onOpenSettings,
    required this.onThemeToggle,
  });

  final VoidCallback onOpenHome;
  final VoidCallback onOpenDownloads;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenPlaylists;
  final VoidCallback onOpenSettings;
  final VoidCallback onThemeToggle;

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<QueueItemData> _items = QueueSampleData.items;
  QueuePriority? _priority;
  QueueStateView _stateView = QueueStateView.pending;
  String _searchQuery = '';
  bool _schedulerPaused = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredItems;
    final pendingCount = _items
        .where((item) => item.status == QueueItemSampleStatus.pending)
        .length;
    final estimatedSize = _items.fold<double>(
      0,
      (total, item) => total + item.sizeInGigabytes,
    );
    final summary =
        '$pendingCount pending ${pendingCount == 1 ? 'item' : 'items'} · '
        '${estimatedSize.toStringAsFixed(2)} GB estimated · Max 2 concurrent downloads';

    return Scaffold(
      body: Row(
        children: [
          QueueSidebar(
            onOpenHome: widget.onOpenHome,
            onOpenDownloads: widget.onOpenDownloads,
            onOpenHistory: widget.onOpenHistory,
            onOpenPlaylists: widget.onOpenPlaylists,
            onOpenSettings: widget.onOpenSettings,
            onThemeToggle: widget.onThemeToggle,
            onUnavailable: _showSampleNotice,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1152),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: _buildContent(summary, visibleItems),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<QueueItemData> get _filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return _items.where((item) {
      final matchesPriority = _priority == null || item.priority == _priority;
      final matchesQuery =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.source.toLowerCase().contains(query) ||
          item.format.toLowerCase().contains(query);
      return matchesPriority && matchesQuery;
    }).toList();
  }

  Widget _buildContent(String summary, List<QueueItemData> visibleItems) {
    final highCount = _items
        .where((item) => item.priority == QueuePriority.high)
        .length;
    final normalCount = _items.length - highCount;
    final showEmptyState =
        _stateView == QueueStateView.empty ||
        _items.isEmpty ||
        visibleItems.isEmpty;
    final showFilteredEmpty =
        _items.isNotEmpty &&
        visibleItems.isEmpty &&
        _stateView != QueueStateView.empty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.md,
          children: [
            QueueHeader(summary: summary),
            QueueControls(
              isPaused: _schedulerPaused,
              isEmpty: _items.isEmpty,
              onClear: _clearQueue,
              onPauseResume: _toggleQueuePause,
              onStartAll: _startAll,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        QueueFilterBar(
          searchController: _searchController,
          priority: _priority,
          stateView: _stateView,
          pendingCount: _items
              .where((item) => item.status == QueueItemSampleStatus.pending)
              .length,
          highCount: highCount,
          normalCount: normalCount,
          onSearchChanged: (query) => setState(() => _searchQuery = query),
          onPriorityChanged: (priority) => setState(() => _priority = priority),
          onStateChanged: _selectState,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (_schedulerPaused && _stateView != QueueStateView.empty) ...[
          QueuePausedBanner(onResume: _resumeQueue),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (showEmptyState)
          QueueEmptyState(
            isFiltered: showFilteredEmpty,
            onAddMedia: showFilteredEmpty ? _clearFilters : widget.onOpenHome,
          )
        else
          _buildTable(visibleItems),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Sample queue only · no real downloads will start',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildTable(List<QueueItemData> items) => LayoutBuilder(
    builder: (context, constraints) => SurfaceCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: constraints.maxWidth < QueueTableHeader.minWidth
                ? QueueTableHeader.minWidth
                : constraints.maxWidth,
            child: Column(
              children: [
                const QueueTableHeader(),
                for (var index = 0; index < items.length; index++)
                  QueueItemCard(
                    item: items[index],
                    index: _items.indexWhere(
                      (item) => item.id == items[index].id,
                    ),
                    itemCount: _items.length,
                    onMoveUp: () => _moveItem(items[index].id, -1),
                    onMoveDown: () => _moveItem(items[index].id, 1),
                    onStatusAction: () => _toggleItemStatus(items[index].id),
                    onRemove: () => _removeItem(items[index].id),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  void _selectState(QueueStateView view) {
    setState(() {
      _stateView = view;
      if (view == QueueStateView.pending) _schedulerPaused = false;
      if (view == QueueStateView.paused) _schedulerPaused = true;
    });
  }

  void _toggleQueuePause() {
    if (_schedulerPaused) {
      _resumeQueue();
      return;
    }
    setState(() {
      _schedulerPaused = true;
      _stateView = QueueStateView.paused;
    });
    _showSampleNotice('Queue scheduler paused in the sample view');
  }

  void _resumeQueue() {
    setState(() {
      _schedulerPaused = false;
      _stateView = QueueStateView.pending;
    });
    _showSampleNotice('Queue scheduler resumed in the sample view');
  }

  void _startAll() {
    setState(() {
      _schedulerPaused = false;
      _stateView = QueueStateView.pending;
      _items = [
        for (final item in _items)
          if (item.status != QueueItemSampleStatus.downloading)
            item.copyWith(
              status: QueueItemSampleStatus.downloading,
              progress: item.progress == 0 ? .18 : item.progress,
            )
          else
            item,
      ];
    });
    _showSampleNotice('Sample queue marked as downloading');
  }

  void _toggleItemStatus(String id) {
    final item = _items.firstWhere((item) => item.id == id);
    final nextStatus = switch (item.status) {
      QueueItemSampleStatus.pending => QueueItemSampleStatus.downloading,
      QueueItemSampleStatus.downloading => QueueItemSampleStatus.paused,
      QueueItemSampleStatus.paused => QueueItemSampleStatus.pending,
    };
    setState(() {
      _items = [
        for (final current in _items)
          if (current.id == id)
            current.copyWith(
              status: nextStatus,
              progress:
                  nextStatus == QueueItemSampleStatus.downloading &&
                      current.progress == 0
                  ? .18
                  : current.progress,
            )
          else
            current,
      ];
    });
    _showSampleNotice('${item.title} marked ${_statusLabel(nextStatus)}');
  }

  void _moveItem(String id, int offset) {
    final oldIndex = _items.indexWhere((item) => item.id == id);
    final newIndex = oldIndex + offset;
    if (oldIndex < 0 || newIndex < 0 || newIndex >= _items.length) return;
    setState(() {
      final items = [..._items];
      final item = items.removeAt(oldIndex);
      items.insert(newIndex, item);
      _items = items;
    });
    _showSampleNotice('Sample queue order updated');
  }

  void _removeItem(String id) {
    setState(() {
      _items = _items.where((item) => item.id != id).toList();
      if (_items.isEmpty) _stateView = QueueStateView.empty;
    });
    _showSampleNotice('Item removed from the sample queue');
  }

  void _clearQueue() {
    setState(() {
      _items = [];
      _schedulerPaused = false;
      _stateView = QueueStateView.empty;
    });
    _showSampleNotice('Sample queue cleared');
  }

  void _clearFilters() {
    setState(() {
      _priority = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  String _statusLabel(QueueItemSampleStatus status) => switch (status) {
    QueueItemSampleStatus.pending => 'Pending',
    QueueItemSampleStatus.downloading => 'Downloading',
    QueueItemSampleStatus.paused => 'Paused',
  };

  void _showSampleNotice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$message · sample only, no real queue changed.'),
        ),
      );
  }
}
