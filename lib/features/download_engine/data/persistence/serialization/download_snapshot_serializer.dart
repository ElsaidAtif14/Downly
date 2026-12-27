import 'dart:convert';

import '../../../domain/values/download_numeric_limits.dart';
import '../models/download_task_store_snapshot.dart';
import '../models/snapshot_envelope.dart';
import 'canonical_json_writer.dart';
import 'canonical_utc_timestamp.dart';
import 'download_snapshot_checksum.dart';
import 'download_snapshot_deserialization_result.dart';
import 'download_snapshot_rejection_reason.dart';
import 'download_snapshot_serialization_result.dart';
import 'download_snapshot_v1_codec.dart';
import 'serialized_download_snapshot.dart';

/// Serializes and deserializes canonical Snapshot V1 envelopes.
///
/// Envelope metadata belongs outside the payload. The payload is produced and
/// consumed exclusively through [DownloadSnapshotV1Codec], and its checksum is
/// computed over the exact canonical payload string. This serializer performs
/// no storage I/O, recovery classification, clock access, or source URL work.
abstract final class DownloadSnapshotSerializer {
  static const Set<String> _envelopeKeys = <String>{
    'canonicalPayloadJson',
    'checksumSha256',
    'generation',
    'schemaVersion',
    'writtenAt',
  };

  /// Serializes [snapshot] into a canonical Snapshot V1 envelope.
  ///
  /// [writtenAt] must be UTC and representable by [CanonicalUtcTimestamp].
  /// Documented payload representation failures are returned as rejected
  /// results without producing partial serialized output.
  static DownloadSnapshotSerializationResult serialize(
    DownloadTaskStoreSnapshot snapshot, {
    required DateTime writtenAt,
  }) {
    try {
      CanonicalUtcTimestamp.formatUtc(writtenAt);
    } on ArgumentError {
      return const DownloadSnapshotSerializationRejected(
        reason: DownloadSnapshotRejectionReason.invalidWrittenAt,
      );
    }

    final String canonicalPayloadJson;
    try {
      canonicalPayloadJson = DownloadSnapshotV1Codec.encode(snapshot);
    } on ArgumentError {
      return const DownloadSnapshotSerializationRejected(
        reason: DownloadSnapshotRejectionReason.unrepresentableSnapshot,
      );
    } on FormatException {
      return const DownloadSnapshotSerializationRejected(
        reason: DownloadSnapshotRejectionReason.unrepresentableSnapshot,
      );
    }

    final checksumSha256 = DownloadSnapshotChecksum.compute(
      canonicalPayloadJson,
    );
    final envelope = SnapshotEnvelope(
      schemaVersion: DownloadSnapshotV1Codec.schemaVersion,
      generation: snapshot.generation,
      writtenAt: writtenAt,
      checksumSha256: checksumSha256,
      canonicalPayloadJson: canonicalPayloadJson,
    );
    final serializedEnvelope = _encodeEnvelope(envelope);

    return DownloadSnapshotSerializationSucceeded(
      serializedSnapshot: SerializedDownloadSnapshot(
        envelope: envelope,
        serializedEnvelope: serializedEnvelope,
      ),
    );
  }

  /// Strictly deserializes a canonical Snapshot V1 envelope.
  ///
  /// Malformed, unsupported, checksum-invalid, payload-invalid, and
  /// generation-inconsistent input is represented as a rejected result.
  /// Unexpected implementation failures propagate.
  static DownloadSnapshotDeserializationResult deserialize(
    String serializedEnvelope,
  ) {
    final Object? decoded;
    try {
      decoded = jsonDecode(serializedEnvelope);
    } on FormatException {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }

    final String canonicalEnvelopeJson;
    try {
      canonicalEnvelopeJson = CanonicalJsonWriter.encode(decoded);
    } on ArgumentError {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    } on FormatException {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }
    if (canonicalEnvelopeJson != serializedEnvelope) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }

    if (decoded is! Map) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }
    final root = <String, Object?>{};
    for (final entry in decoded.entries) {
      final key = entry.key;
      if (key is! String) {
        return const DownloadSnapshotDeserializationRejected(
          reason: DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }
      root[key] = entry.value;
    }

    final rawSchemaVersion = root['schemaVersion'];
    if (rawSchemaVersion is! int || !_isPositiveSafeInteger(rawSchemaVersion)) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }
    if (rawSchemaVersion != DownloadSnapshotV1Codec.schemaVersion) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
      );
    }

    for (final key in root.keys) {
      if (!_envelopeKeys.contains(key)) {
        return const DownloadSnapshotDeserializationRejected(
          reason: DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }
    }
    for (final key in _envelopeKeys) {
      if (!root.containsKey(key)) {
        return const DownloadSnapshotDeserializationRejected(
          reason: DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }
    }

    final rawGeneration = root['generation'];
    if (rawGeneration is! int || !_isNonNegativeSafeInteger(rawGeneration)) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }

    final rawWrittenAt = root['writtenAt'];
    if (rawWrittenAt is! String) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }
    final DateTime writtenAt;
    try {
      writtenAt = CanonicalUtcTimestamp.parseUtc(rawWrittenAt);
    } on FormatException {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }

    final rawChecksum = root['checksumSha256'];
    if (rawChecksum is! String ||
        !DownloadSnapshotChecksum.isValidSha256Hex(rawChecksum)) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }

    final rawPayload = root['canonicalPayloadJson'];
    if (rawPayload is! String || rawPayload.isEmpty) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    }

    final envelope = SnapshotEnvelope(
      schemaVersion: rawSchemaVersion,
      generation: rawGeneration,
      writtenAt: writtenAt,
      checksumSha256: rawChecksum,
      canonicalPayloadJson: rawPayload,
    );

    if (!DownloadSnapshotChecksum.verify(
      canonicalPayloadJson: envelope.canonicalPayloadJson,
      checksumSha256: envelope.checksumSha256,
    )) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.checksumMismatch,
      );
    }

    final DownloadTaskStoreSnapshot snapshot;
    try {
      snapshot = DownloadSnapshotV1Codec.decode(envelope.canonicalPayloadJson);
    } on FormatException {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.invalidPayload,
      );
    }

    if (envelope.generation != snapshot.generation) {
      return const DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.generationMismatch,
      );
    }

    return DownloadSnapshotDeserializationSucceeded(
      envelope: envelope,
      snapshot: snapshot,
    );
  }

  static String _encodeEnvelope(SnapshotEnvelope envelope) {
    return CanonicalJsonWriter.encode(<String, Object?>{
      'canonicalPayloadJson': envelope.canonicalPayloadJson,
      'checksumSha256': envelope.checksumSha256,
      'generation': envelope.generation,
      'schemaVersion': envelope.schemaVersion,
      'writtenAt': CanonicalUtcTimestamp.formatUtc(envelope.writtenAt),
    });
  }

  static bool _isPositiveSafeInteger(Object? value) {
    return value is int &&
        value >= 1 &&
        value <= DownloadNumericLimits.maxSafeInteger;
  }

  static bool _isNonNegativeSafeInteger(Object? value) {
    return value is int &&
        value >= 0 &&
        value <= DownloadNumericLimits.maxSafeInteger;
  }
}
