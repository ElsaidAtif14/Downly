import '../entities/download_task.dart';

/// Persistence port for download tasks.
abstract interface class DownloadTaskRepository {
  /// Loads all persisted tasks.
  Future<List<DownloadTask>> loadAll();

  /// Watches persisted task snapshots.
  Stream<List<DownloadTask>> watchAll();

  /// Finds one task by identifier, or null when it does not exist.
  Future<DownloadTask?> findById(String id);

  /// Inserts or replaces [task].
  ///
  /// When [expectedRevision] is provided, the stored task must still have that
  /// revision before the write is accepted.
  Future<void> upsert(DownloadTask task, {int? expectedRevision});

  /// Deletes the task with [id] if present.
  Future<void> delete(String id);
}
