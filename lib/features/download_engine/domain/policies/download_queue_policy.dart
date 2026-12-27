import '../entities/download_task.dart';
import '../enums/download_status.dart';

/// Pure queue scheduling policy with configurable concurrency.
///
/// Queued tasks are ordered FIFO by creation time, with the task identifier as
/// a deterministic tie-breaker. Only downloading tasks count as active.
class DownloadQueuePolicy {
  factory DownloadQueuePolicy({
    int maxConcurrentDownloads = defaultMaxConcurrentDownloads,
  }) {
    if (maxConcurrentDownloads <= 0) {
      throw ArgumentError.value(
        maxConcurrentDownloads,
        'maxConcurrentDownloads',
        'must be greater than zero',
      );
    }
    return DownloadQueuePolicy._(maxConcurrentDownloads);
  }

  const DownloadQueuePolicy._(this.maxConcurrentDownloads);

  static const int defaultMaxConcurrentDownloads = 2;

  /// Maximum number of tasks that may be downloading at once.
  final int maxConcurrentDownloads;

  /// Counts tasks currently in the downloading status.
  int activeDownloadCount(Iterable<DownloadTask> tasks) {
    return tasks
        .where((task) => task.status == DownloadStatus.downloading)
        .length;
  }

  /// Remaining concurrency slots, never below zero.
  int availableSlots(Iterable<DownloadTask> tasks) {
    final available = maxConcurrentDownloads - activeDownloadCount(tasks);
    return available < 0 ? 0 : available;
  }

  /// Returns tasks ordered deterministically for queue selection.
  List<DownloadTask> orderForExecution(Iterable<DownloadTask> tasks) {
    final ordered = tasks.toList(growable: false);
    final sortable = [...ordered];
    sortable.sort((a, b) {
      final byCreation = a.createdAt.compareTo(b.createdAt);
      return byCreation != 0 ? byCreation : a.id.compareTo(b.id);
    });
    return List.unmodifiable(sortable);
  }

  /// Selects queued tasks that may start without exceeding concurrency.
  List<DownloadTask> selectNextStarts(Iterable<DownloadTask> tasks) {
    final allTasks = tasks.toList(growable: false);
    final slots = availableSlots(allTasks);
    if (slots == 0) return const [];
    final queued = orderForExecution(
      allTasks.where((task) => task.status == DownloadStatus.queued),
    );
    return List.unmodifiable(queued.take(slots));
  }
}
