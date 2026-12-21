import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'queue_sample_data.dart';
import 'widgets/mobile_queue_empty_state.dart';
import 'widgets/mobile_queue_header.dart';
import 'widgets/mobile_queue_item_card.dart';

class MobileQueueScreen extends StatefulWidget {
  const MobileQueueScreen({
    super.key,
    required this.onBack,
    this.handleSystemBack = true,
  });

  final VoidCallback onBack;
  final bool handleSystemBack;

  @override
  State<MobileQueueScreen> createState() => _MobileQueueScreenState();
}

class _MobileQueueScreenState extends State<MobileQueueScreen> {
  List<QueueItemData> _items = QueueSampleData.mobileItems;

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            MobileQueueHeader(
              onBack: widget.onBack,
              maxActive: QueueSampleData.maxConcurrentDownloads,
            ),
            Expanded(
              child: _items.isEmpty
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.sm,
                        AppSpacing.xl,
                        AppSpacing.xxxl,
                      ),
                      child: MobileQueueEmptyState(
                        onOpenDownloads: widget.onBack,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.sm,
                        AppSpacing.xl,
                        AppSpacing.xxxl,
                      ),
                      itemCount: _items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return MobileQueueItemCard(
                          item: item,
                          index: index,
                          canMoveUp: index > 0,
                          canMoveDown: index < _items.length - 1,
                          onMoveUp: () => _moveItem(index, -1),
                          onMoveDown: () => _moveItem(index, 1),
                          onRemove: () => _removeItem(index),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
    if (!widget.handleSystemBack) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) widget.onBack();
      },
      child: scaffold,
    );
  }

  void _moveItem(int index, int offset) {
    final newIndex = index + offset;
    if (newIndex < 0 || newIndex >= _items.length) return;
    final item = _items[index];
    setState(() {
      final updated = [..._items];
      updated.removeAt(index);
      updated.insert(newIndex, item);
      _items = updated;
    });
    _showFeedback(
      'Moved ${item.title} to #${newIndex + 1} · sample queue only.',
    );
  }

  void _removeItem(int index) {
    final item = _items[index];
    setState(() {
      _items = [..._items]..removeAt(index);
    });
    _showFeedback(
      'Removed ${item.title} from the queue · no downloaded file was deleted.',
    );
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
