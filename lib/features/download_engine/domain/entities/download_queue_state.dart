import '../values/download_numeric_limits.dart';
import 'download_retry_deadline.dart';

/// Immutable persisted metadata for the download queue.
///
/// This model owns queue ordering, pause state, and supplied retry deadlines.
/// It does not verify that [orderedTaskIds] matches currently queued task
/// records; that combined invariant belongs to the engine snapshot. Stale
/// deadlines referencing tasks that no longer exist are valid and preserved.
class DownloadQueueState {
  factory DownloadQueueState({
    int revision = 0,
    bool isPaused = false,
    List<String> orderedTaskIds = const <String>[],
    List<DownloadRetryDeadline> retryDeadlines =
        const <DownloadRetryDeadline>[],
    required DateTime updatedAt,
  }) {
    DownloadNumericLimits.requireNonNegative(revision, 'revision');
    if (!updatedAt.isUtc) {
      throw ArgumentError.value(updatedAt, 'updatedAt', 'must be in UTC');
    }

    final normalizedTaskIds = <String>[];
    final seenTaskIds = <String>{};
    for (final taskId in orderedTaskIds) {
      final normalizedTaskId = taskId.trim();
      if (normalizedTaskId.isEmpty) {
        throw ArgumentError.value(
          taskId,
          'orderedTaskIds',
          'must not contain empty task IDs',
        );
      }
      if (!seenTaskIds.add(normalizedTaskId)) {
        throw ArgumentError.value(
          taskId,
          'orderedTaskIds',
          'must not contain duplicate task IDs',
        );
      }
      normalizedTaskIds.add(normalizedTaskId);
    }

    final copiedDeadlines = <DownloadRetryDeadline>[];
    final deadlineTaskIds = <String>{};
    for (final deadline in retryDeadlines) {
      if (!deadlineTaskIds.add(deadline.taskId)) {
        throw ArgumentError.value(
          deadline.taskId,
          'retryDeadlines',
          'must not contain duplicate task IDs',
        );
      }
      copiedDeadlines.add(deadline);
    }

    return DownloadQueueState._(
      revision: revision,
      isPaused: isPaused,
      orderedTaskIds: List<String>.unmodifiable(normalizedTaskIds),
      retryDeadlines: List<DownloadRetryDeadline>.unmodifiable(copiedDeadlines),
      updatedAt: updatedAt,
    );
  }

  const DownloadQueueState._({
    required this.revision,
    required this.isPaused,
    required this.orderedTaskIds,
    required this.retryDeadlines,
    required this.updatedAt,
  });

  /// Optimistic-concurrency revision of the persisted queue metadata.
  final int revision;

  /// Whether automatic queue execution is paused.
  final bool isPaused;

  /// Ordered identifiers of queued tasks, without duplicates.
  final List<String> orderedTaskIds;

  /// Supplied retry deadlines keyed by unique task identifier.
  final List<DownloadRetryDeadline> retryDeadlines;

  /// UTC instant when this queue metadata was last updated.
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      other is DownloadQueueState &&
      other.revision == revision &&
      other.isPaused == isPaused &&
      _sameTaskIds(other.orderedTaskIds, orderedTaskIds) &&
      _sameRetryDeadlines(other.retryDeadlines, retryDeadlines) &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    revision,
    isPaused,
    Object.hashAll(orderedTaskIds),
    Object.hashAll(retryDeadlines),
    updatedAt,
  );

  @override
  String toString() =>
      'DownloadQueueState(revision: $revision, isPaused: $isPaused, '
      'orderedTaskIds: $orderedTaskIds, retryDeadlines: $retryDeadlines, '
      'updatedAt: $updatedAt)';
}

bool _sameTaskIds(List<String> first, List<String> second) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

bool _sameRetryDeadlines(
  List<DownloadRetryDeadline> first,
  List<DownloadRetryDeadline> second,
) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}
