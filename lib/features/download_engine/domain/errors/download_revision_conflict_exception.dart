/// Thrown when an update is attempted against a stale task revision.
class DownloadRevisionConflictException implements Exception {
  const DownloadRevisionConflictException({
    required this.taskId,
    required this.expectedRevision,
    required this.actualRevision,
  });

  final String taskId;
  final int expectedRevision;
  final int actualRevision;

  @override
  String toString() =>
      'DownloadRevisionConflictException(taskId: $taskId, '
      'expectedRevision: $expectedRevision, actualRevision: $actualRevision)';
}
