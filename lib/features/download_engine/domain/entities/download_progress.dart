/// Immutable byte-progress snapshot for a download task.
///
/// Progress is informational only and never proves successful completion.
/// When the total size is unknown, [fraction] is null instead of fabricating
/// a percentage.
class DownloadProgress {
  factory DownloadProgress({required int receivedBytes, int? totalBytes}) {
    if (receivedBytes < 0) {
      throw ArgumentError.value(
        receivedBytes,
        'receivedBytes',
        'must not be negative',
      );
    }
    if (totalBytes != null) {
      if (totalBytes < 0) {
        throw ArgumentError.value(
          totalBytes,
          'totalBytes',
          'must not be negative',
        );
      }
      if (receivedBytes > totalBytes) {
        throw ArgumentError(
          'receivedBytes ($receivedBytes) must not exceed totalBytes '
          '($totalBytes).',
        );
      }
    }
    return DownloadProgress._(
      receivedBytes: receivedBytes,
      totalBytes: totalBytes,
    );
  }

  const DownloadProgress._({required this.receivedBytes, this.totalBytes});

  /// Progress before any bytes have been received and with unknown total size.
  static const initial = DownloadProgress._(receivedBytes: 0);

  /// Bytes confirmed as received for the current attempt.
  final int receivedBytes;

  /// Total expected bytes when known, otherwise null.
  final int? totalBytes;

  /// Whether the total expected size is known.
  bool get hasKnownTotal => totalBytes != null;

  /// Remaining bytes when the total is known, otherwise null.
  int? get remainingBytes {
    final total = totalBytes;
    return total == null ? null : total - receivedBytes;
  }

  /// Completion ratio in the range 0..1, or null when the total is unknown.
  ///
  /// A zero-byte known total yields 1.0. This ratio is informational only and
  /// must not be treated as proof that the task is completed.
  double? get fraction {
    final total = totalBytes;
    if (total == null) return null;
    if (total == 0) return 1;
    return receivedBytes / total;
  }

  /// Returns a copy with updated received bytes, preserving the total.
  DownloadProgress withReceivedBytes(int receivedBytes) {
    return DownloadProgress(
      receivedBytes: receivedBytes,
      totalBytes: totalBytes,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DownloadProgress &&
      other.receivedBytes == receivedBytes &&
      other.totalBytes == totalBytes;

  @override
  int get hashCode => Object.hash(receivedBytes, totalBytes);

  @override
  String toString() =>
      'DownloadProgress(receivedBytes: $receivedBytes, totalBytes: $totalBytes)';
}
