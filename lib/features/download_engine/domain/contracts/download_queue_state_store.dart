import '../entities/download_queue_state.dart';
import '../policies/download_retry_policy.dart';

/// Application-facing persistence port for queue metadata.
///
/// This is an application-facing queue API, not an independent persistence
/// engine. Its implementation must delegate every mutation to the same
/// `DownloadTaskStore` transactional mechanism used for task records so queue
/// state and task records commit together in one `DownloadEngineSnapshot`.
/// It must not own a separate mutex, lease, storage key, A/B snapshot, cache,
/// or transaction runner.
///
/// [load] and [watch] must derive from the shared committed task-store
/// snapshots. When [expectedQueueRevision] is supplied, implementations must
/// check it inside the shared transaction before any mutation. Retry methods
/// receive a supplied deadline; persistence must never calculate retry delays.
abstract interface class DownloadQueueStateStore {
  /// Loads queue metadata from the shared committed store snapshot.
  Future<DownloadQueueState> load();

  /// Watches queue metadata derived from the shared committed store snapshots.
  Stream<DownloadQueueState> watch();

  /// Sets whether the queue is paused.
  ///
  /// The mutation must execute through the shared transaction and validate
  /// [expectedQueueRevision], when provided, before changing any state.
  Future<void> setQueuePaused(bool paused, {int? expectedQueueRevision});

  /// Replaces the queue order with an exact permutation of queued task IDs.
  ///
  /// The mutation must execute through the shared transaction, validate
  /// [expectedQueueRevision] before changing any state, and validate ordering
  /// against the queued task records in that same transaction.
  Future<void> reorder(
    List<String> orderedTaskIds, {
    int? expectedQueueRevision,
  });

  /// Stores [nextRetryAt] as the supplied retry deadline for [taskId].
  ///
  /// [retryPolicy] is used for eligibility validation against the
  /// transactional task state. The persistence layer stores the supplied UTC
  /// deadline and must not calculate retry delays. The mutation and any
  /// [expectedQueueRevision] check execute in the shared transaction.
  Future<void> scheduleRetry(
    String taskId,
    DateTime nextRetryAt, {
    required DownloadRetryPolicy retryPolicy,
    int? expectedQueueRevision,
  });

  /// Removes the retry deadline for [taskId], including a stale deadline whose
  /// task record no longer exists.
  ///
  /// The mutation must execute through the shared transaction and validate
  /// [expectedQueueRevision], when provided, before changing any state.
  Future<void> clearRetry(String taskId, {int? expectedQueueRevision});
}
