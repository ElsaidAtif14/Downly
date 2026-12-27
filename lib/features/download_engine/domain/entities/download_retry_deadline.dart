/// Immutable retry deadline associated with one download task.
///
/// This value object stores a supplied UTC deadline only. It does not check
/// task existence, failure status, retry eligibility, or the current time, and
/// it never calculates retry delays.
class DownloadRetryDeadline {
  factory DownloadRetryDeadline({
    required String taskId,
    required DateTime nextRetryAt,
  }) {
    final normalizedTaskId = taskId.trim();
    if (normalizedTaskId.isEmpty) {
      throw ArgumentError.value(taskId, 'taskId', 'must not be empty');
    }
    if (!nextRetryAt.isUtc) {
      throw ArgumentError.value(nextRetryAt, 'nextRetryAt', 'must be in UTC');
    }
    return DownloadRetryDeadline._(
      taskId: normalizedTaskId,
      nextRetryAt: nextRetryAt,
    );
  }

  const DownloadRetryDeadline._({
    required this.taskId,
    required this.nextRetryAt,
  });

  /// Identifier of the task this deadline applies to.
  final String taskId;

  /// Supplied UTC instant at which the task becomes eligible for retry.
  final DateTime nextRetryAt;

  @override
  bool operator ==(Object other) =>
      other is DownloadRetryDeadline &&
      other.taskId == taskId &&
      other.nextRetryAt == nextRetryAt;

  @override
  int get hashCode => Object.hash(taskId, nextRetryAt);

  @override
  String toString() =>
      'DownloadRetryDeadline(taskId: $taskId, nextRetryAt: $nextRetryAt)';
}
