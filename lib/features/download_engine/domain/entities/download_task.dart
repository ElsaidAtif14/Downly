import '../enums/download_phase.dart';
import '../enums/download_status.dart';
import '../errors/download_revision_conflict_exception.dart';
import '../errors/invalid_download_state_transition_exception.dart';
import '../policies/download_state_transition_policy.dart';
import 'download_capabilities.dart';
import 'download_destination.dart';
import 'download_failure.dart';
import 'download_progress.dart';
import 'download_request.dart';

/// Private sentinel distinguishing an omitted capability argument from an
/// explicit `null` in copy and transition operations.
class _UnspecifiedCapabilities extends DownloadCapabilities {
  const _UnspecifiedCapabilities();
}

const _unspecifiedCapabilities = _UnspecifiedCapabilities();

/// Immutable aggregate describing one download task.
///
/// [status] is the durable lifecycle state. [phase] is optional transient
/// execution detail that is only valid while downloading. Neither progress
/// nor phase may be used as a substitute for an explicit completed status.
class DownloadTask {
  factory DownloadTask({
    required String id,
    required DownloadRequest request,
    DownloadStatus status = DownloadStatus.queued,
    DownloadPhase? phase,
    DownloadProgress progress = DownloadProgress.initial,
    DownloadCapabilities? capabilities = DownloadCapabilities.none,
    int retryCount = 0,
    DownloadFailure? failure,
    int revision = 0,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw ArgumentError.value(id, 'id', 'must not be empty');
    }
    if (retryCount < 0) {
      throw ArgumentError.value(
        retryCount,
        'retryCount',
        'must not be negative',
      );
    }
    if (revision < 0) {
      throw ArgumentError.value(revision, 'revision', 'must not be negative');
    }
    final resolvedUpdatedAt = updatedAt ?? createdAt;
    if (resolvedUpdatedAt.isBefore(createdAt)) {
      throw ArgumentError('updatedAt must not be before createdAt.');
    }
    return DownloadTask._(
      id: normalizedId,
      request: request,
      status: status,
      phase: phase,
      progress: progress,
      capabilities: capabilities,
      retryCount: retryCount,
      failure: failure,
      revision: revision,
      createdAt: createdAt,
      updatedAt: resolvedUpdatedAt,
    );
  }

  DownloadTask._({
    required this.id,
    required this.request,
    required this.status,
    required this.phase,
    required this.progress,
    required this.capabilities,
    required this.retryCount,
    required this.failure,
    required this.revision,
    required this.createdAt,
    required this.updatedAt,
  }) {
    if (status != DownloadStatus.downloading && phase != null) {
      throw ArgumentError(
        'An execution phase is only valid while downloading.',
      );
    }
    if (status == DownloadStatus.failed && failure == null) {
      throw ArgumentError('A failed task must include a failure.');
    }
    if (status != DownloadStatus.failed && failure != null) {
      throw ArgumentError('Only failed tasks may include a failure.');
    }
  }

  /// Stable task identifier.
  final String id;

  /// Validated direct download request, free of credentials and headers.
  final DownloadRequest request;

  /// Durable lifecycle state.
  final DownloadStatus status;

  /// Transient execution phase while downloading; null otherwise.
  final DownloadPhase? phase;

  /// Latest byte-progress snapshot. Informational only.
  final DownloadProgress progress;

  /// Capabilities reported by the executor for this task.
  ///
  /// Null means runtime capabilities are unknown, such as after hydration from
  /// persistence. Unknown capabilities never grant optional pause or resume
  /// behavior.
  final DownloadCapabilities? capabilities;

  /// Number of retries already scheduled for this task.
  final int retryCount;

  /// Structured failure when [status] is failed; null otherwise.
  final DownloadFailure? failure;

  /// Monotonically increasing optimistic-concurrency revision.
  final int revision;

  /// When the task was created.
  final DateTime createdAt;

  /// When the task was last updated.
  final DateTime updatedAt;

  Uri get sourceUri => request.sourceUri;
  DownloadDestination get destination => request.destination;

  void _ensureExpectedRevision(int? expectedRevision) {
    if (expectedRevision != null && expectedRevision != revision) {
      throw DownloadRevisionConflictException(
        taskId: id,
        expectedRevision: expectedRevision,
        actualRevision: revision,
      );
    }
  }

  /// Returns an updated immutable copy with [revision] incremented.
  ///
  /// When [expectedRevision] is provided it must match the current revision,
  /// otherwise [DownloadRevisionConflictException] is thrown. This method only
  /// updates non-lifecycle fields. Lifecycle state changes must go through
  /// [transitionTo] or [retry] so policy rules and capabilities are enforced.
  DownloadTask copyWith({
    int? expectedRevision,
    DownloadRequest? request,
    DownloadPhase? phase,
    bool clearPhase = false,
    DownloadProgress? progress,
    DownloadCapabilities? capabilities = _unspecifiedCapabilities,
    DateTime? updatedAt,
  }) {
    _ensureExpectedRevision(expectedRevision);
    if (clearPhase && phase != null) {
      throw ArgumentError('Cannot set and clear the execution phase together.');
    }
    final resolvedCapabilities =
        identical(capabilities, _unspecifiedCapabilities)
        ? this.capabilities
        : capabilities;
    return DownloadTask(
      id: id,
      request: request ?? this.request,
      status: status,
      phase: clearPhase ? null : (phase ?? this.phase),
      progress: progress ?? this.progress,
      capabilities: resolvedCapabilities,
      retryCount: retryCount,
      failure: failure,
      revision: revision + 1,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Returns an immutable task moved to [target] after policy validation.
  ///
  /// Throws [InvalidDownloadStateTransitionException] when the transition is
  /// not allowed by [DownloadStateTransitionPolicy], including when required
  /// pause/resume capabilities are missing. Use [retry] to move a failed task
  /// back to queued. Transient execution phase and failure fields are cleared
  /// when leaving their respective statuses.
  DownloadTask transitionTo(
    DownloadStatus target, {
    int? expectedRevision,
    DownloadPhase? phase,
    DownloadProgress? progress,
    DownloadCapabilities? capabilities = _unspecifiedCapabilities,
    DownloadFailure? failure,
    DateTime? updatedAt,
  }) {
    _ensureExpectedRevision(expectedRevision);
    if (target != DownloadStatus.downloading && phase != null) {
      throw ArgumentError(
        'An execution phase is only valid while transitioning to downloading.',
      );
    }
    if (target == DownloadStatus.failed && failure == null) {
      throw ArgumentError('A failed task must include a failure.');
    }
    if (target != DownloadStatus.failed && failure != null) {
      throw ArgumentError('Only failed tasks may include a failure.');
    }
    final resolvedCapabilities =
        identical(capabilities, _unspecifiedCapabilities)
        ? this.capabilities
        : capabilities;
    DownloadStateTransitionPolicy.ensureTransition(
      from: status,
      to: target,
      capabilities: resolvedCapabilities,
    );
    return DownloadTask(
      id: id,
      request: request,
      status: target,
      phase: target == DownloadStatus.downloading ? phase : null,
      progress: progress ?? this.progress,
      capabilities: resolvedCapabilities,
      retryCount: retryCount,
      failure: target == DownloadStatus.failed ? failure : null,
      revision: revision + 1,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Explicitly retries a failed task and returns it to queued.
  ///
  /// Only failed tasks with a retryable failure and remaining retries under
  /// [maxRetries] may be retried. The retry count is incremented and the prior
  /// failure is cleared. Throws [InvalidDownloadStateTransitionException] when
  /// retry is not allowed.
  DownloadTask retry({
    required int maxRetries,
    int? expectedRevision,
    DateTime? updatedAt,
  }) {
    _ensureExpectedRevision(expectedRevision);
    if (maxRetries < 0) {
      throw ArgumentError.value(
        maxRetries,
        'maxRetries',
        'must not be negative',
      );
    }
    DownloadStateTransitionPolicy.ensureRetry(
      from: status,
      to: DownloadStatus.queued,
    );
    final currentFailure = failure;
    final retryableFailure =
        currentFailure != null &&
        currentFailure.isRetryable &&
        (currentFailure.httpStatusCode == null ||
            DownloadFailure.isRetryableHttpStatusCode(
              currentFailure.httpStatusCode!,
            ));
    if (!retryableFailure || retryCount >= maxRetries) {
      throw InvalidDownloadStateTransitionException(
        from: status,
        to: DownloadStatus.queued,
        isRetry: true,
      );
    }
    return DownloadTask(
      id: id,
      request: request,
      status: DownloadStatus.queued,
      phase: null,
      progress: progress,
      capabilities: capabilities,
      retryCount: retryCount + 1,
      failure: null,
      revision: revision + 1,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DownloadTask &&
      other.id == id &&
      other.request == request &&
      other.status == status &&
      other.phase == phase &&
      other.progress == progress &&
      other.capabilities == capabilities &&
      other.retryCount == retryCount &&
      other.failure == failure &&
      other.revision == revision &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    request,
    status,
    phase,
    progress,
    capabilities,
    retryCount,
    failure,
    revision,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'DownloadTask(id: $id, status: $status, phase: $phase, '
      'revision: $revision)';
}
