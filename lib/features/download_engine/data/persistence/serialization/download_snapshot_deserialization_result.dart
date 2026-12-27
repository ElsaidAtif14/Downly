import '../models/download_task_store_snapshot.dart';
import '../models/snapshot_envelope.dart';
import 'download_snapshot_rejection_reason.dart';

/// Outcome of deserializing a stored download snapshot envelope.
sealed class DownloadSnapshotDeserializationResult {
  const DownloadSnapshotDeserializationResult();
}

/// Deserialization validated the envelope and decoded its payload.
final class DownloadSnapshotDeserializationSucceeded
    extends DownloadSnapshotDeserializationResult {
  const DownloadSnapshotDeserializationSucceeded({
    required this.envelope,
    required this.snapshot,
  });

  /// Validated envelope metadata and canonical payload string.
  final SnapshotEnvelope envelope;

  /// Decoded committed snapshot payload.
  final DownloadTaskStoreSnapshot snapshot;

  @override
  bool operator ==(Object other) =>
      other is DownloadSnapshotDeserializationSucceeded &&
      other.envelope == envelope &&
      other.snapshot == snapshot;

  @override
  int get hashCode => Object.hash(envelope, snapshot);

  @override
  String toString() =>
      'DownloadSnapshotDeserializationSucceeded(envelope: $envelope, '
      'snapshot: $snapshot)';
}

/// Deserialization rejected the stored envelope.
final class DownloadSnapshotDeserializationRejected
    extends DownloadSnapshotDeserializationResult {
  const DownloadSnapshotDeserializationRejected({required this.reason});

  /// Safe machine-readable rejection classification.
  final DownloadSnapshotRejectionReason reason;

  @override
  bool operator ==(Object other) =>
      other is DownloadSnapshotDeserializationRejected &&
      other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  @override
  String toString() =>
      'DownloadSnapshotDeserializationRejected(reason: $reason)';
}
