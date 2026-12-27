import '../enums/download_phase.dart';
import 'download_progress.dart';

/// Snapshot of an execution that the platform executor still considers live.
class ExecutorSnapshot {
  factory ExecutorSnapshot({
    required String taskId,
    required DownloadPhase phase,
    DownloadProgress progress = DownloadProgress.initial,
  }) {
    final normalizedTaskId = taskId.trim();
    if (normalizedTaskId.isEmpty) {
      throw ArgumentError.value(taskId, 'taskId', 'must not be empty');
    }
    return ExecutorSnapshot._(
      taskId: normalizedTaskId,
      phase: phase,
      progress: progress,
    );
  }

  const ExecutorSnapshot._({
    required this.taskId,
    required this.phase,
    required this.progress,
  });

  final String taskId;
  final DownloadPhase phase;
  final DownloadProgress progress;

  @override
  bool operator ==(Object other) =>
      other is ExecutorSnapshot &&
      other.taskId == taskId &&
      other.phase == phase &&
      other.progress == progress;

  @override
  int get hashCode => Object.hash(taskId, phase, progress);
}
