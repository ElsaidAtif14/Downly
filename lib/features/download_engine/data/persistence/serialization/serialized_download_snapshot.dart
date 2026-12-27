import '../models/snapshot_envelope.dart';

/// Canonical serialized snapshot envelope and its parsed metadata.
///
/// This model does not parse, validate, or compute checksums. Instances are
/// produced by the snapshot serializer.
final class SerializedDownloadSnapshot {
  const SerializedDownloadSnapshot({
    required this.envelope,
    required this.serializedEnvelope,
  });

  /// Parsed envelope metadata and canonical payload string.
  final SnapshotEnvelope envelope;

  /// Complete canonical envelope JSON ready for opaque storage.
  final String serializedEnvelope;

  @override
  bool operator ==(Object other) =>
      other is SerializedDownloadSnapshot &&
      other.envelope == envelope &&
      other.serializedEnvelope == serializedEnvelope;

  @override
  int get hashCode => Object.hash(envelope, serializedEnvelope);

  @override
  String toString() =>
      'SerializedDownloadSnapshot(schemaVersion: '
      '${envelope.schemaVersion}, generation: ${envelope.generation}, '
      'writtenAt: ${envelope.writtenAt}, '
      'serializedLength: ${serializedEnvelope.length})';
}
