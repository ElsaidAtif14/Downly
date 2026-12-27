import '../../../domain/entities/download_queue_state.dart';
import '../../../domain/values/download_numeric_limits.dart';
import 'download_engine_snapshot.dart';
import 'download_task_record.dart';

/// Immutable committed view returned by the transactional task store.
class DownloadTaskStoreSnapshot {
  factory DownloadTaskStoreSnapshot({
    required int generation,
    required DownloadEngineSnapshot engineSnapshot,
  }) {
    DownloadNumericLimits.requireNonNegative(generation, 'generation');
    return DownloadTaskStoreSnapshot._(
      generation: generation,
      engineSnapshot: engineSnapshot,
    );
  }

  const DownloadTaskStoreSnapshot._({
    required this.generation,
    required this.engineSnapshot,
  });

  /// Monotonically increasing committed snapshot generation.
  final int generation;

  /// Complete task and queue payload for this generation.
  final DownloadEngineSnapshot engineSnapshot;

  /// Task records from [engineSnapshot].
  List<DownloadTaskRecord> get records => engineSnapshot.records;

  /// Queue metadata from [engineSnapshot].
  DownloadQueueState get queueState => engineSnapshot.queueState;

  @override
  bool operator ==(Object other) =>
      other is DownloadTaskStoreSnapshot &&
      other.generation == generation &&
      other.engineSnapshot == engineSnapshot;

  @override
  int get hashCode => Object.hash(generation, engineSnapshot);

  @override
  String toString() =>
      'DownloadTaskStoreSnapshot(generation: $generation, '
      'records: ${records.length}, queueRevision: ${queueState.revision})';
}
