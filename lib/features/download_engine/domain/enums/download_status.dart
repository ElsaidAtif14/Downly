/// Durable, user-visible lifecycle state of a download task.
///
/// This is intentionally distinct from the transient execution phase reported
/// while a task is downloading.
enum DownloadStatus {
  queued,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}
