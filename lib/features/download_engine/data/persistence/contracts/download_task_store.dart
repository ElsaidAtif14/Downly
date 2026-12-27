import 'dart:async';

import '../models/download_task_store_snapshot.dart';
import 'download_state_transaction.dart';

/// Callback operating on one candidate transaction.
///
/// The callback return value is never a commit signal; only calling
/// [DownloadStateTransaction.commit] expresses commit intent.
typedef DownloadStateTransactionCallback<T> = FutureOr<T> Function(
  DownloadStateTransaction transaction,
);

/// Application-facing atomic store contract for download state.
///
/// This is the single transaction entry point for task records and queue
/// metadata. Queue mutations must delegate through [mutate] rather than owning
/// an independent queue transaction, mutex, lease, cache, watcher, or storage
/// lifecycle.
///
/// No snapshot may be published before the callback returns successfully and
/// explicit commit intent has been requested through the transaction. The
/// runner owns validation, serialization, checksums, publication, and recovery.
abstract interface class DownloadTaskStore {
  /// Loads the currently committed snapshot.
  Future<DownloadTaskStoreSnapshot> load();

  /// Watches committed snapshot changes.
  Stream<DownloadTaskStoreSnapshot> watch();

  /// Runs [action] against one candidate transaction and returns its result
  /// when the transaction commits.
  ///
  /// [action] executes against a candidate based on the committed store state.
  /// Its return value is never a commit signal; only calling
  /// [DownloadStateTransaction.commit] requests commit.
  ///
  /// When [expectedGeneration] is provided, it is checked before [action] is
  /// invoked. If the currently committed generation differs, the operation is
  /// rejected with `DownloadTaskStoreGenerationConflictException`; [action] is
  /// not invoked, no candidate mutation occurs, and no snapshot is published.
  ///
  /// [action] may complete successfully without calling
  /// [DownloadStateTransaction.commit]. In that case no snapshot is published,
  /// `mutate` throws `DownloadTransactionNotCommittedException`, and the
  /// callback's return value is not returned as a successful mutation result.
  /// Publication occurs only when [action] succeeds and explicitly requests
  /// commit.
  Future<T> mutate<T>(
    DownloadStateTransactionCallback<T> action, {
    int? expectedGeneration,
  });
}
