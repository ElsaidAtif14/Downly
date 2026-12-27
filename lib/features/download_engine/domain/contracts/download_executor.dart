import '../entities/download_capabilities.dart';
import '../entities/download_task.dart';
import '../entities/executor_snapshot.dart';
import 'download_executor_event.dart';

/// Platform transfer execution port.
///
/// Implementations own bytes over the network; task lifecycle and persistence
/// remain in the application/domain layers.
abstract interface class DownloadExecutor {
  /// Whether this executor can run on the current platform.
  Future<bool> isSupported();

  /// Reports actual transfer capabilities for [task].
  Future<DownloadCapabilities> capabilitiesFor(DownloadTask task);

  /// Starts executing [task].
  Future<void> start(DownloadTask task);

  /// Requests pausing the active execution for [taskId] when supported.
  Future<void> pause(String taskId);

  /// Requests resuming a paused execution for [taskId] when supported.
  Future<void> resume(String taskId);

  /// Cancels execution for [taskId] and abandons partial data.
  Future<void> cancel(String taskId);

  /// Returns executions still active in the platform after a restart.
  Future<List<ExecutorSnapshot>> reconcileActiveExecutions();

  /// Structured transfer facts reported by the executor.
  Stream<DownloadExecutorEvent> get events;
}
