import '../domain/entities/download_request.dart';
import '../domain/entities/download_task.dart';

/// Application-facing contract for coordinating the download engine.
abstract interface class DownloadEngine {
  /// Watches task snapshots for presentation.
  Stream<List<DownloadTask>> watchTasks();

  /// Loads the current task snapshot.
  Future<List<DownloadTask>> loadTasks();

  /// Validates and persists a new queued task for [request].
  Future<DownloadTask> enqueue(DownloadRequest request);

  /// Requests pausing a task when supported.
  Future<void> pause(String taskId);

  /// Requests resuming a paused task when supported.
  Future<void> resume(String taskId);

  /// Explicitly retries a failed task when the retry policy allows it.
  Future<void> retry(String taskId);

  /// Cancels a task that is not terminal.
  Future<void> cancel(String taskId);

  /// Removes a task record.
  Future<void> remove(String taskId);

  /// Persists a new execution order for queued tasks.
  Future<void> reorderTasks(List<String> orderedIds);

  /// Pauses or resumes starting queued tasks.
  Future<void> setQueuePaused(bool paused);

  /// Reconciles unfinished tasks with live platform executions after restart.
  Future<void> recover();
}
