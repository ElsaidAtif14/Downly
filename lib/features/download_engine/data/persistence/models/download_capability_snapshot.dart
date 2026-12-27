import '../../../domain/entities/download_capabilities.dart';

/// Immutable diagnostic record of executor capabilities at persistence time.
///
/// This is diagnostic data only. It is never runtime capability authority and
/// must not be converted back into [DownloadCapabilities].
class DownloadCapabilitySnapshot {
  const DownloadCapabilitySnapshot({
    this.canPause = false,
    this.canResume = false,
    this.supportsRangeRequests = false,
  });

  /// Captures diagnostic flags from a runtime capability report.
  factory DownloadCapabilitySnapshot.fromCapabilities(
    DownloadCapabilities capabilities,
  ) {
    return DownloadCapabilitySnapshot(
      canPause: capabilities.canPause,
      canResume: capabilities.canResume,
      supportsRangeRequests: capabilities.supportsRangeRequests,
    );
  }

  final bool canPause;
  final bool canResume;
  final bool supportsRangeRequests;

  @override
  bool operator ==(Object other) =>
      other is DownloadCapabilitySnapshot &&
      other.canPause == canPause &&
      other.canResume == canResume &&
      other.supportsRangeRequests == supportsRangeRequests;

  @override
  int get hashCode => Object.hash(canPause, canResume, supportsRangeRequests);

  @override
  String toString() =>
      'DownloadCapabilitySnapshot(canPause: $canPause, '
      'canResume: $canResume, '
      'supportsRangeRequests: $supportsRangeRequests)';
}
