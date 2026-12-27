/// Transient execution phase reported while a task is downloading.
///
/// A phase is never a task status and must not be used as proof that a
/// download has completed.
enum DownloadPhase {
  preparing,
  connecting,
  transferring,
  finalizing,
  verifying,
}
