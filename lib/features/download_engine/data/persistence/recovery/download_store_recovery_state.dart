import 'download_store_block_reason.dart';

/// Immutable recovery and writability state for the persisted snapshot store.
///
/// Block reasons are independent. This model preserves every active reason and
/// does not implement recovery, clearing, or classification workflows.
class DownloadStoreRecoveryState {
  factory DownloadStoreRecoveryState({
    Set<DownloadStoreBlockReason> activeBlocks =
        const <DownloadStoreBlockReason>{},
    bool hasDefinitiveWritableClassification = false,
  }) {
    return DownloadStoreRecoveryState._(
      activeBlocks: Set<DownloadStoreBlockReason>.unmodifiable(
        Set<DownloadStoreBlockReason>.of(activeBlocks),
      ),
      hasDefinitiveWritableClassification: hasDefinitiveWritableClassification,
    );
  }

  const DownloadStoreRecoveryState._({
    required this.activeBlocks,
    required this.hasDefinitiveWritableClassification,
  });

  /// Independent reasons currently blocking store writes.
  final Set<DownloadStoreBlockReason> activeBlocks;

  /// Whether the store has been definitively classified as writable.
  final bool hasDefinitiveWritableClassification;

  /// Whether writes are currently allowed.
  ///
  /// Writable requires both an empty block set and a definitive writable
  /// classification.
  bool get isWritable =>
      activeBlocks.isEmpty && hasDefinitiveWritableClassification;

  @override
  bool operator ==(Object other) =>
      other is DownloadStoreRecoveryState &&
      _sameBlocks(other.activeBlocks, activeBlocks) &&
      other.hasDefinitiveWritableClassification ==
          hasDefinitiveWritableClassification;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(activeBlocks),
    hasDefinitiveWritableClassification,
  );

  @override
  String toString() =>
      'DownloadStoreRecoveryState(activeBlocks: $activeBlocks, '
      'hasDefinitiveWritableClassification: '
      '$hasDefinitiveWritableClassification, isWritable: $isWritable)';
}

bool _sameBlocks(
  Set<DownloadStoreBlockReason> first,
  Set<DownloadStoreBlockReason> second,
) {
  return first.length == second.length && first.containsAll(second);
}
