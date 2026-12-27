import '../../../domain/entities/download_queue_state.dart';
import '../models/download_task_record.dart';
import 'download_transaction_state.dart';

/// Application-facing candidate transaction for persisted download state.
///
/// ## Transaction lifecycle
/// - [commit] is synchronous and expresses commit intent only. It never
///   persists a snapshot.
/// - The transaction callback must return successfully before the runner may
///   validate, serialize, checksum, or publish a candidate snapshot.
/// - A successful callback without commit intent must not publish a snapshot.
/// - A failed callback must not publish a snapshot.
/// - A commit request seals the candidate against further mutations.
/// - Repeated commit requests before closure are idempotent.
/// - Mutation or commit after closure fails with
///   `DownloadTransactionClosedException`.
/// - Reads after closure expose immutable transaction data.
/// - [DownloadTransactionState.indeterminate] is a permanent terminal state
///   for that transaction.
///
/// ## Secure URL operations
/// - [writeSourceUrl] accepts a URI and returns an opaque reference, never the
///   stored URL.
/// - Calling [writeSourceUrl] after commit has been requested but before
///   transaction closure throws `DownloadTransactionCommitRequestedException`.
/// - Calling [writeSourceUrl] after transaction closure throws
///   `DownloadTransactionClosedException`.
/// - Every started operation must be awaited before finalization or cleanup.
/// - Calling [commit] while secure URL operations remain pending throws
///   `DownloadTransactionPendingOperationException`.
/// - A commit rejected because secure URL operations are pending does not set
///   [commitRequested] and does not seal the candidate.
/// - Once pending secure URL operations complete successfully, [commit] may be
///   requested.
/// - A failed secure URL operation must surface as a transaction failure and
///   must never be silently ignored.
///
/// ## Snapshot consistency
/// Queue state and task records belong to the same transaction snapshot.
/// Queue mutations must use the same `DownloadTaskStore` transaction path; no
/// independent queue transaction, mutex, lease, storage adapter, cache, or
/// watcher is permitted.
abstract interface class DownloadStateTransaction {
  /// Current transaction lifecycle state.
  DownloadTransactionState get state;

  /// Whether synchronous commit intent has been requested.
  bool get commitRequested;

  /// Generation of the committed snapshot this candidate is based on.
  int get baseGeneration;

  /// Immutable candidate task records.
  List<DownloadTaskRecord> get records;

  /// Candidate queue metadata committed with [records].
  DownloadQueueState get queueState;

  /// Finds a candidate record by [taskId], or null when absent.
  DownloadTaskRecord? findRecord(String taskId);

  /// Inserts or replaces [record] in the candidate.
  ///
  /// Throws `DownloadTransactionCommitRequestedException` after commit intent
  /// has been requested but before closure, and
  /// `DownloadTransactionClosedException` after closure.
  void putRecord(DownloadTaskRecord record);

  /// Removes the candidate record with [taskId] when present.
  ///
  /// Throws `DownloadTransactionCommitRequestedException` after commit intent
  /// has been requested but before closure, and
  /// `DownloadTransactionClosedException` after closure.
  void removeRecord(String taskId);

  /// Replaces the candidate queue metadata.
  ///
  /// The replacement queue state commits atomically with [records]. Throws
  /// `DownloadTransactionCommitRequestedException` after commit intent has
  /// been requested but before closure, and
  /// `DownloadTransactionClosedException` after closure.
  void replaceQueueState(DownloadQueueState queueState);

  /// Writes [sourceUri] to secure storage and returns its opaque reference.
  ///
  /// The returned value is never the source URL. Calling this method after
  /// commit has been requested but before transaction closure throws
  /// `DownloadTransactionCommitRequestedException`. Calling it after
  /// transaction closure throws `DownloadTransactionClosedException`. The
  /// operation must be awaited before finalization or cleanup; a failed secure
  /// URL operation must surface as a transaction failure and must never be
  /// silently ignored.
  Future<String> writeSourceUrl(Uri sourceUri);

  /// Requests commit intent without performing persistence.
  ///
  /// Repeated requests before closure are idempotent. Throws
  /// `DownloadTransactionPendingOperationException` when secure URL operations
  /// are pending; a commit rejected for that reason does not set
  /// [commitRequested] and does not seal the candidate. Once pending secure URL
  /// operations complete successfully, commit may be requested. Throws
  /// `DownloadTransactionClosedException` after transaction closure.
  void commit();
}
