import 'package:downly/features/download_engine/data/persistence/models/download_engine_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_store_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/snapshot_envelope.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_deserialization_result.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_rejection_reason.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_serialization_result.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/serialized_download_snapshot.dart';
import 'package:downly/features/download_engine/domain/entities/download_queue_state.dart';
import 'package:flutter_test/flutter_test.dart';

const _checksum =
    '0123456789abcdef0123456789abcdef'
    '0123456789abcdef0123456789abcdef';
const _payloadMarker = 'SECRET_PAYLOAD_MARKER';
const _envelopeMarker = 'SECRET_ENVELOPE_MARKER';

SnapshotEnvelope _envelope({
  int generation = 0,
  String payload = '{"marker":"$_payloadMarker"}',
}) {
  return SnapshotEnvelope(
    schemaVersion: 1,
    generation: generation,
    writtenAt: DateTime.utc(2026, 1, 2, 3, 4, 5),
    checksumSha256: _checksum,
    canonicalPayloadJson: payload,
  );
}

SerializedDownloadSnapshot _serialized({
  SnapshotEnvelope? envelope,
  String serializedEnvelope =
      '{"canonicalPayloadJson":"$_envelopeMarker","generation":0}',
}) {
  return SerializedDownloadSnapshot(
    envelope: envelope ?? _envelope(),
    serializedEnvelope: serializedEnvelope,
  );
}

DownloadTaskStoreSnapshot _snapshot({int generation = 0}) {
  return DownloadTaskStoreSnapshot(
    generation: generation,
    engineSnapshot: DownloadEngineSnapshot(
      records: const [],
      queueState: DownloadQueueState(updatedAt: DateTime.utc(2026, 1, 1)),
    ),
  );
}

void main() {
  group('DownloadSnapshotRejectionReason', () {
    test('declares the approved rejection reasons', () {
      expect(DownloadSnapshotRejectionReason.values, [
        DownloadSnapshotRejectionReason.unrepresentableSnapshot,
        DownloadSnapshotRejectionReason.invalidWrittenAt,
        DownloadSnapshotRejectionReason.malformedEnvelope,
        DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
        DownloadSnapshotRejectionReason.checksumMismatch,
        DownloadSnapshotRejectionReason.invalidPayload,
        DownloadSnapshotRejectionReason.generationMismatch,
      ]);
      expect(
        DownloadSnapshotRejectionReason.values.map((reason) => reason.name),
        [
          'unrepresentableSnapshot',
          'invalidWrittenAt',
          'malformedEnvelope',
          'unsupportedSchemaVersion',
          'checksumMismatch',
          'invalidPayload',
          'generationMismatch',
        ],
      );
    });
  });

  group('SerializedDownloadSnapshot', () {
    test('implements equality and hashCode for all fields', () {
      final first = _serialized();
      final same = _serialized();
      expect(first, same);
      expect(first.hashCode, same.hashCode);

      final variants = <SerializedDownloadSnapshot>[
        _serialized(envelope: _envelope(generation: 1)),
        _serialized(envelope: _envelope(payload: '{"marker":"other"}')),
        _serialized(serializedEnvelope: '{"other":true}'),
      ];
      for (final variant in variants) {
        expect(first, isNot(variant));
      }
    });

    test('toString does not expose serialized payload content', () {
      final text = _serialized().toString();
      expect(text, contains('schemaVersion: 1'));
      expect(text, contains('generation: 0'));
      expect(text, isNot(contains(_payloadMarker)));
      expect(text, isNot(contains(_envelopeMarker)));
    });
  });

  group('DownloadSnapshotSerializationResult', () {
    test('supports success and rejected variants', () {
      final success = DownloadSnapshotSerializationSucceeded(
        serializedSnapshot: _serialized(),
      );
      expect(success, isA<DownloadSnapshotSerializationResult>());
      expect(success.serializedSnapshot, _serialized());
      expect(success.toString(), contains('Succeeded'));
      expect(success.toString(), isNot(contains(_payloadMarker)));
      expect(success.toString(), isNot(contains(_envelopeMarker)));

      const rejected = DownloadSnapshotSerializationRejected(
        reason: DownloadSnapshotRejectionReason.invalidWrittenAt,
      );
      expect(rejected, isA<DownloadSnapshotSerializationResult>());
      expect(rejected.reason, DownloadSnapshotRejectionReason.invalidWrittenAt);
      expect(
        rejected.toString(),
        'DownloadSnapshotSerializationRejected('
        'reason: DownloadSnapshotRejectionReason.invalidWrittenAt)',
      );
    });

    test('implements equality and hashCode', () {
      final first = DownloadSnapshotSerializationSucceeded(
        serializedSnapshot: _serialized(),
      );
      final same = DownloadSnapshotSerializationSucceeded(
        serializedSnapshot: _serialized(),
      );
      final different = DownloadSnapshotSerializationSucceeded(
        serializedSnapshot: _serialized(envelope: _envelope(generation: 1)),
      );
      expect(first, same);
      expect(first.hashCode, same.hashCode);
      expect(first, isNot(different));

      const rejected = DownloadSnapshotSerializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
      const sameRejected = DownloadSnapshotSerializationRejected(
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
      const differentRejected = DownloadSnapshotSerializationRejected(
        reason: DownloadSnapshotRejectionReason.checksumMismatch,
      );
      expect(rejected, sameRejected);
      expect(rejected.hashCode, sameRejected.hashCode);
      expect(rejected, isNot(differentRejected));
    });
  });

  group('DownloadSnapshotDeserializationResult', () {
    test('supports success and rejected variants safely', () {
      final success = DownloadSnapshotDeserializationSucceeded(
        envelope: _envelope(),
        snapshot: _snapshot(),
      );
      expect(success, isA<DownloadSnapshotDeserializationResult>());
      expect(success.toString(), contains('Succeeded'));
      expect(success.toString(), isNot(contains(_payloadMarker)));
      expect(success.toString(), isNot(contains(_envelopeMarker)));

      const rejected = DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.checksumMismatch,
      );
      expect(rejected, isA<DownloadSnapshotDeserializationResult>());
      expect(rejected.reason, DownloadSnapshotRejectionReason.checksumMismatch);
      expect(
        rejected.toString(),
        'DownloadSnapshotDeserializationRejected('
        'reason: DownloadSnapshotRejectionReason.checksumMismatch)',
      );
    });

    test('implements equality and hashCode', () {
      final first = DownloadSnapshotDeserializationSucceeded(
        envelope: _envelope(),
        snapshot: _snapshot(),
      );
      final same = DownloadSnapshotDeserializationSucceeded(
        envelope: _envelope(),
        snapshot: _snapshot(),
      );
      final differentEnvelope = DownloadSnapshotDeserializationSucceeded(
        envelope: _envelope(generation: 1),
        snapshot: _snapshot(),
      );
      final differentSnapshot = DownloadSnapshotDeserializationSucceeded(
        envelope: _envelope(),
        snapshot: _snapshot(generation: 1),
      );
      expect(first, same);
      expect(first.hashCode, same.hashCode);
      expect(first, isNot(differentEnvelope));
      expect(first, isNot(differentSnapshot));

      const rejected = DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.invalidPayload,
      );
      const sameRejected = DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.invalidPayload,
      );
      const differentRejected = DownloadSnapshotDeserializationRejected(
        reason: DownloadSnapshotRejectionReason.generationMismatch,
      );
      expect(rejected, sameRejected);
      expect(rejected.hashCode, sameRejected.hashCode);
      expect(rejected, isNot(differentRejected));
    });
  });
}
