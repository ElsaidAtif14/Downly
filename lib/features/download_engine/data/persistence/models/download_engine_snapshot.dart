import '../../../domain/entities/download_queue_state.dart';
import '../../../domain/enums/download_status.dart';
import 'download_task_record.dart';

/// Immutable, serialization-independent payload of one persisted store state.
///
/// Task records and queue metadata belong to one atomic snapshot. Queue order
/// must be an exact permutation of the identifiers of queued task records.
class DownloadEngineSnapshot {
  factory DownloadEngineSnapshot({
    required List<DownloadTaskRecord> records,
    required DownloadQueueState queueState,
  }) {
    final copiedRecords = List<DownloadTaskRecord>.of(records);
    final recordIds = <String>{};
    final queuedRecordIds = <String>{};
    for (final record in copiedRecords) {
      if (!recordIds.add(record.id)) {
        throw ArgumentError.value(
          record.id,
          'records',
          'must not contain duplicate task IDs',
        );
      }
      if (record.status == DownloadStatus.queued) {
        queuedRecordIds.add(record.id);
      }
    }

    final orderedIds = queueState.orderedTaskIds;
    if (orderedIds.length != queuedRecordIds.length) {
      throw ArgumentError(
        'queueState.orderedTaskIds must exactly match all queued task IDs.',
      );
    }
    for (final taskId in orderedIds) {
      if (!queuedRecordIds.contains(taskId)) {
        throw ArgumentError.value(
          taskId,
          'queueState.orderedTaskIds',
          'must contain only IDs of queued task records',
        );
      }
    }

    return DownloadEngineSnapshot._(
      records: List<DownloadTaskRecord>.unmodifiable(copiedRecords),
      queueState: queueState,
    );
  }

  const DownloadEngineSnapshot._({
    required this.records,
    required this.queueState,
  });

  /// Immutable task records included in this snapshot.
  final List<DownloadTaskRecord> records;

  /// Queue metadata committed together with [records].
  final DownloadQueueState queueState;

  @override
  bool operator ==(Object other) =>
      other is DownloadEngineSnapshot &&
      _sameRecords(other.records, records) &&
      other.queueState == queueState;

  @override
  int get hashCode => Object.hash(Object.hashAll(records), queueState);

  @override
  String toString() =>
      'DownloadEngineSnapshot(records: ${records.length}, '
      'queueRevision: ${queueState.revision})';
}

bool _sameRecords(
  List<DownloadTaskRecord> first,
  List<DownloadTaskRecord> second,
) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}
