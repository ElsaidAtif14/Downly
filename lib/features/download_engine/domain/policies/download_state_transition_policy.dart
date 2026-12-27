import '../entities/download_capabilities.dart';
import '../enums/download_status.dart';
import '../errors/invalid_download_state_transition_exception.dart';

/// Pure state-machine rules for download task status transitions.
///
/// Completed and cancelled states are terminal. Failed tasks can only return to
/// queued through the explicit retry transition, never through [canTransition].
abstract final class DownloadStateTransitionPolicy {
  /// Whether a normal lifecycle transition from [from] to [to] is allowed.
  ///
  /// Pause and resume transitions require the matching executor capability.
  /// Null [capabilities] means runtime capabilities are unknown and grants no
  /// optional pause or resume behavior.
  static bool canTransition({
    required DownloadStatus from,
    required DownloadStatus to,
    required DownloadCapabilities? capabilities,
  }) {
    if (from == to) return false;
    return switch (from) {
      DownloadStatus.queued => switch (to) {
        DownloadStatus.downloading || DownloadStatus.cancelled => true,
        DownloadStatus.paused => capabilities?.canPause ?? false,
        _ => false,
      },
      DownloadStatus.downloading => switch (to) {
        DownloadStatus.paused => capabilities?.canPause ?? false,
        DownloadStatus.completed ||
        DownloadStatus.failed ||
        DownloadStatus.cancelled => true,
        _ => false,
      },
      DownloadStatus.paused => switch (to) {
        DownloadStatus.queued ||
        DownloadStatus.downloading => capabilities?.canResume ?? false,
        DownloadStatus.cancelled => true,
        _ => false,
      },
      DownloadStatus.failed => to == DownloadStatus.cancelled,
      DownloadStatus.completed || DownloadStatus.cancelled => false,
    };
  }

  /// Whether an explicit retry transition from [from] to [to] is allowed.
  static bool canRetry({
    required DownloadStatus from,
    required DownloadStatus to,
  }) {
    return from == DownloadStatus.failed && to == DownloadStatus.queued;
  }

  /// Throws [InvalidDownloadStateTransitionException] when not allowed.
  static void ensureTransition({
    required DownloadStatus from,
    required DownloadStatus to,
    required DownloadCapabilities? capabilities,
  }) {
    if (!canTransition(from: from, to: to, capabilities: capabilities)) {
      throw InvalidDownloadStateTransitionException(from: from, to: to);
    }
  }

  /// Throws when the explicit retry transition is not allowed.
  static void ensureRetry({
    required DownloadStatus from,
    required DownloadStatus to,
  }) {
    if (!canRetry(from: from, to: to)) {
      throw InvalidDownloadStateTransitionException(
        from: from,
        to: to,
        isRetry: true,
      );
    }
  }
}
