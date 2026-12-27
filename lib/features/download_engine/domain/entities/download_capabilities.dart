/// Explicit transfer capabilities reported by an executor for a task.
///
/// Unsupported behavior is never implied: every capability defaults to false.
class DownloadCapabilities {
  const DownloadCapabilities({
    this.canPause = false,
    this.canResume = false,
    this.supportsRangeRequests = false,
  });

  /// No optional transfer capabilities are available.
  static const none = DownloadCapabilities();

  /// Whether a running transfer can be paused.
  final bool canPause;

  /// Whether a paused task can be resumed.
  final bool canResume;

  /// Whether the executor can continue a transfer with HTTP range requests.
  final bool supportsRangeRequests;

  @override
  bool operator ==(Object other) =>
      other is DownloadCapabilities &&
      other.canPause == canPause &&
      other.canResume == canResume &&
      other.supportsRangeRequests == supportsRangeRequests;

  @override
  int get hashCode => Object.hash(canPause, canResume, supportsRangeRequests);

  @override
  String toString() =>
      'DownloadCapabilities(canPause: $canPause, canResume: $canResume, '
      'supportsRangeRequests: $supportsRangeRequests)';
}
