import '../enums/download_status.dart';

/// Thrown when a requested download state change is not allowed.
class InvalidDownloadStateTransitionException implements Exception {
  const InvalidDownloadStateTransitionException({
    required this.from,
    required this.to,
    this.isRetry = false,
  });

  final DownloadStatus from;
  final DownloadStatus to;

  /// Whether the rejected transition was an explicit retry attempt.
  final bool isRetry;

  @override
  String toString() {
    final prefix = isRetry ? 'retry ' : '';
    return 'InvalidDownloadStateTransitionException($prefix$from -> $to)';
  }
}
