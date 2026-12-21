import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../dashboard/widgets/mobile_bottom_navigation.dart';
import 'downloads_sample_data.dart';
import 'widgets/mobile_download_card.dart';

class MobileDownloadsScreen extends StatefulWidget {
  const MobileDownloadsScreen({
    super.key,
    required this.onOpenHome,
    this.onBack,
    this.onOpenQueue,
    this.queueCount,
    this.onOpenHistory,
    this.onOpenSettings,
    this.handleSystemBack = true,
  });

  final VoidCallback onOpenHome;
  final VoidCallback? onBack;
  final VoidCallback? onOpenQueue;
  final int? queueCount;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSettings;
  final bool handleSystemBack;

  @override
  State<MobileDownloadsScreen> createState() => _MobileDownloadsScreenState();
}

class _MobileDownloadsScreenState extends State<MobileDownloadsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  DownloadStatus? _filter;
  bool _showQueue = false;
  final Set<String> _removedTitles = {};
  final Map<String, DownloadStatus> _statusOverrides = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleItems();
    final queueCount = widget.onOpenQueue == null
        ? _countForQueue(true)
        : widget.queueCount ?? _countForQueue(true);
    final activeCount = DownloadsSampleData.items.where((item) {
      final status = _statusOverrides[item.title] ?? item.status;
      return !_removedTitles.contains(item.title) &&
          (status == DownloadStatus.downloading ||
              status == DownloadStatus.paused);
    }).length;
    final scaffold = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Downloads',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  Text(
                    '$activeCount active',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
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
                              hintText: 'Search downloads...',
                              prefixIcon: Icon(Icons.search),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton.filledTonal(
                          tooltip: 'Filter downloads',
                          onPressed: _showFilters,
                          icon: const Icon(Icons.tune),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _buildSegmentedControl(context, queueCount),
                    const SizedBox(height: AppSpacing.lg),
                    if (items.isEmpty)
                      _buildEmptyState(context)
                    else
                      for (var i = 0; i < items.length; i++) ...[
                        MobileDownloadCard(
                          item: items[i],
                          status:
                              _statusOverrides[items[i].title] ??
                              items[i].status,
                          onToggle: () => _toggle(items[i]),
                          onRetry: () => _retry(items[i]),
                          onRemove: () => _remove(items[i]),
                          onCompletedAction: () => _message(
                            'This is sample activity; no local file is connected.',
                          ),
                        ),
                        if (i < items.length - 1)
                          const SizedBox(height: AppSpacing.md),
                      ],
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Sample download activity · no real downloads are running',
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
            selected: MobileHomeDestination.downloads,
            onSelected: (destination) {
              if (destination == MobileHomeDestination.downloads) return;
              if (destination == MobileHomeDestination.home) {
                widget.onOpenHome();
              } else if (destination == MobileHomeDestination.history &&
                  widget.onOpenHistory != null) {
                widget.onOpenHistory!();
              } else if (destination == MobileHomeDestination.settings &&
                  widget.onOpenSettings != null) {
                widget.onOpenSettings!();
              } else {
                final label = switch (destination) {
                  MobileHomeDestination.history => 'History',
                  MobileHomeDestination.settings => 'Settings',
                  MobileHomeDestination.home => 'Home',
                  MobileHomeDestination.downloads => 'Downloads',
                };
                _message('Mobile $label is not implemented yet.');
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

  Widget _buildSegmentedControl(BuildContext context, int queueCount) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.standard),
      ),
      child: Row(
        children: [
          _segment('Active (${_countForQueue(false)})', false),
          _segment('Queue ($queueCount)', true),
        ],
      ),
    );
  }

  Widget _segment(String label, bool queue) => Expanded(
    child: Semantics(
      button: true,
      selected: _showQueue == queue,
      child: Material(
        color: _showQueue == queue
            ? Theme.of(context).colorScheme.surfaceContainerHighest
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () {
            if (queue && widget.onOpenQueue != null) {
              widget.onOpenQueue!();
              return;
            }
            setState(() => _showQueue = queue);
          },
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  List<DownloadItemData> _visibleItems() {
    final query = _query.trim().toLowerCase();
    return DownloadsSampleData.items.where((item) {
      if (_removedTitles.contains(item.title)) return false;
      final status = _statusOverrides[item.title] ?? item.status;
      final matchesQueue = _showQueue
          ? status == DownloadStatus.waiting
          : status != DownloadStatus.waiting;
      final matchesStatus = _filter == null || status == _filter;
      final matchesQuery =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.format.toLowerCase().contains(query) ||
          item.amount.toLowerCase().contains(query);
      return matchesQueue && matchesStatus && matchesQuery;
    }).toList();
  }

  int _countForQueue(bool queue) => DownloadsSampleData.items.where((item) {
    final status = _statusOverrides[item.title] ?? item.status;
    return !_removedTitles.contains(item.title) &&
        (queue
            ? status == DownloadStatus.waiting
            : status != DownloadStatus.waiting);
  }).length;

  Widget _buildEmptyState(BuildContext context) {
    final filtered = _query.isNotEmpty || _filter != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Column(
        children: [
          Icon(
            filtered ? Icons.search_off : Icons.download_for_offline_outlined,
            size: 42,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            filtered ? 'No matching downloads' : 'Nothing in this list yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            filtered
                ? 'Try another search or clear the filters.'
                : 'New sample activity will appear here.',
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
    final choice = await showModalBottomSheet<DownloadStatus?>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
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
                'Filter downloads',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final entry in <(String, DownloadStatus?)>[
                ('All statuses', null),
                ('Downloading', DownloadStatus.downloading),
                ('Paused', DownloadStatus.paused),
                ('Waiting', DownloadStatus.waiting),
                ('Completed', DownloadStatus.completed),
                ('Failed', DownloadStatus.failed),
              ])
                ListTile(
                  title: Text(entry.$1),
                  trailing: _filter == entry.$2
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.pop(context, entry.$2),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() => _filter = choice);
  }

  void _toggle(DownloadItemData item) {
    final current = _statusOverrides[item.title] ?? item.status;
    setState(
      () => _statusOverrides[item.title] = current == DownloadStatus.downloading
          ? DownloadStatus.paused
          : DownloadStatus.downloading,
    );
    _message('Sample status changed. No real download state changed.');
  }

  void _retry(DownloadItemData item) {
    setState(() => _statusOverrides[item.title] = DownloadStatus.downloading);
    _message('Retry shown as sample activity. No download was started.');
  }

  void _remove(DownloadItemData item) {
    setState(() => _removedTitles.add(item.title));
    _message('Removed ${item.title} from this sample list.');
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = null;
    });
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
