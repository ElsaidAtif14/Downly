import '../entities/download_failure.dart';
import '../entities/download_progress.dart';
import '../enums/download_phase.dart';

/// Structured facts emitted by a platform download executor.
sealed class DownloadExecutorEvent {
  const DownloadExecutorEvent({required this.taskId});

  final String taskId;
}

final class DownloadExecutionStarted extends DownloadExecutorEvent {
  const DownloadExecutionStarted({
    required super.taskId,
    this.phase = DownloadPhase.preparing,
  });

  final DownloadPhase phase;
}

final class DownloadExecutionProgress extends DownloadExecutorEvent {
  const DownloadExecutionProgress({
    required super.taskId,
    required this.progress,
  });

  final DownloadProgress progress;
}

final class DownloadExecutionPhaseChanged extends DownloadExecutorEvent {
  const DownloadExecutionPhaseChanged({
    required super.taskId,
    required this.phase,
  });

  final DownloadPhase phase;
}

final class DownloadExecutionPaused extends DownloadExecutorEvent {
  const DownloadExecutionPaused({required super.taskId});
}

final class DownloadExecutionCompleted extends DownloadExecutorEvent {
  const DownloadExecutionCompleted({required super.taskId});
}

final class DownloadExecutionFailed extends DownloadExecutorEvent {
  const DownloadExecutionFailed({required super.taskId, required this.failure});

  final DownloadFailure failure;
}

final class DownloadExecutionCancelled extends DownloadExecutorEvent {
  const DownloadExecutionCancelled({required super.taskId});
}
