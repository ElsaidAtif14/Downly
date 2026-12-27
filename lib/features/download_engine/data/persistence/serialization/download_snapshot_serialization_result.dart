import 'download_snapshot_rejection_reason.dart';
import 'serialized_download_snapshot.dart';

/// Outcome of serializing a committed download store snapshot.
sealed class DownloadSnapshotSerializationResult {
  const DownloadSnapshotSerializationResult();
}

/// Serialization produced a canonical envelope string.
final class DownloadSnapshotSerializationSucceeded
    extends DownloadSnapshotSerializationResult {
  const DownloadSnapshotSerializationSucceeded({
    required this.serializedSnapshot,
  });

  /// Serialized envelope and its parsed metadata.
  final SerializedDownloadSnapshot serializedSnapshot;

  @override
  bool operator ==(Object other) =>
      other is DownloadSnapshotSerializationSucceeded &&
      other.serializedSnapshot == serializedSnapshot;

  @override
  int get hashCode => serializedSnapshot.hashCode;

  @override
  String toString() =>
      'DownloadSnapshotSerializationSucceeded('
      'serializedSnapshot: $serializedSnapshot)';
}

/// Serialization rejected the snapshot without producing envelope content.
final class DownloadSnapshotSerializationRejected
    extends DownloadSnapshotSerializationResult {
  const DownloadSnapshotSerializationRejected({required this.reason});

  /// Safe machine-readable rejection classification.
  final DownloadSnapshotRejectionReason reason;

  @override
  bool operator ==(Object other) =>
      other is DownloadSnapshotSerializationRejected && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  @override
  String toString() => 'DownloadSnapshotSerializationRejected(reason: $reason)';
}
