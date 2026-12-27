import 'package:downly/features/download_engine/data/persistence/contracts/download_state_storage.dart';
import 'package:downly/features/download_engine/data/persistence/contracts/download_storage_slot.dart';
import 'package:downly/features/download_engine/data/persistence/contracts/download_storage_slot_read.dart';
import 'package:downly/features/download_engine/data/persistence/contracts/download_storage_write_result.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_engine_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_store_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/snapshot_envelope.dart';
import 'package:downly/features/download_engine/data/persistence/recovery/download_slot_snapshot_inspection_result.dart';
import 'package:downly/features/download_engine/data/persistence/recovery/download_slot_snapshot_inspector.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/canonical_json_writer.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_checksum.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_rejection_reason.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_serializer.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_v1_codec.dart';
import 'package:downly/features/download_engine/domain/entities/download_queue_state.dart';
import 'package:flutter_test/flutter_test.dart';

final _writtenAt = DateTime.utc(2026, 1, 2, 3, 4, 5, 123, 456);
const _writtenAtText = '2026-01-02T03:04:05.123456Z';

DownloadTaskStoreSnapshot _minimalSnapshot({int generation = 0}) {
  return DownloadTaskStoreSnapshot(
    generation: generation,
    engineSnapshot: DownloadEngineSnapshot(
      records: const [],
      queueState: DownloadQueueState(updatedAt: DateTime.utc(2026, 1, 1)),
    ),
  );
}

String _envelopeJson({
  required String canonicalPayloadJson,
  int generation = 0,
  int schemaVersion = 1,
  String? checksumSha256,
}) {
  return CanonicalJsonWriter.encode(<String, Object?>{
    'canonicalPayloadJson': canonicalPayloadJson,
    'checksumSha256':
        checksumSha256 ??
        DownloadSnapshotChecksum.compute(canonicalPayloadJson),
    'generation': generation,
    'schemaVersion': schemaVersion,
    'writtenAt': _writtenAtText,
  });
}

String _validEnvelopeFor(DownloadTaskStoreSnapshot snapshot) {
  return _envelopeJson(
    canonicalPayloadJson: DownloadSnapshotV1Codec.encode(snapshot),
    generation: snapshot.generation,
  );
}

String _wrongChecksumFor(String payload) {
  final expected = DownloadSnapshotChecksum.compute(payload);
  return expected == '0' * 64 ? '1' * 64 : '0' * 64;
}

final class _FakeDownloadStateStorage implements DownloadStateStorage {
  _FakeDownloadStateStorage(this._onRead);

  final DownloadStorageSlotRead Function(DownloadStorageSlot slot) _onRead;
  final List<DownloadStorageSlot> readSlots = <DownloadStorageSlot>[];
  int writeCalls = 0;

  @override
  Future<DownloadStorageSlotRead> readSlot(DownloadStorageSlot slot) async {
    readSlots.add(slot);
    return _onRead(slot);
  }

  @override
  Future<DownloadStorageWriteResult> writeSlot({
    required DownloadStorageSlot slot,
    required String serializedEnvelope,
  }) async {
    writeCalls++;
    throw StateError('writeSlot must not be called by slot inspection.');
  }
}

DownloadSlotSnapshotInspector _inspectorWithCalls(
  DownloadStateStorage storage,
  List<String> calls,
) {
  return DownloadSlotSnapshotInspector(
    storage,
    deserializer: (serializedEnvelope) {
      calls.add(serializedEnvelope);
      return DownloadSnapshotSerializer.deserialize(serializedEnvelope);
    },
  );
}

Future<void> _expectCorruptClassification({
  required DownloadStorageSlot slot,
  required String envelope,
  required DownloadSnapshotRejectionReason reason,
}) async {
  final storage = _FakeDownloadStateStorage(
    (_) => DownloadStorageSlotRead(slot: slot, serializedEnvelope: envelope),
  );
  final calls = <String>[];
  final inspector = _inspectorWithCalls(storage, calls);

  final result = await inspector.inspect(slot);

  expect(
    result,
    DownloadSlotSnapshotCorruptOrPartial(slot: slot, reason: reason),
  );
  expect(calls, [envelope]);
  expect(storage.readSlots, [slot]);
  expect(storage.writeCalls, 0);
}

void main() {
  group('DownloadSlotSnapshotInspectionResult', () {
    test('exposes variant fields and types', () {
      const absent = DownloadSlotSnapshotAbsent(slot: DownloadStorageSlot.a);
      expect(absent, isA<DownloadSlotSnapshotInspectionResult>());
      expect(absent.slot, DownloadStorageSlot.a);

      final envelope = SnapshotEnvelope(
        schemaVersion: 1,
        generation: 0,
        writtenAt: _writtenAt,
        checksumSha256: DownloadSnapshotChecksum.compute('{}'),
        canonicalPayloadJson: '{}',
      );
      final snapshot = _minimalSnapshot();
      final valid = DownloadSlotSnapshotValid(
        slot: DownloadStorageSlot.b,
        envelope: envelope,
        snapshot: snapshot,
      );
      expect(valid, isA<DownloadSlotSnapshotInspectionResult>());
      expect(valid.slot, DownloadStorageSlot.b);
      expect(valid.envelope, same(envelope));
      expect(valid.snapshot, same(snapshot));

      const future = DownloadSlotSnapshotFutureSchema(
        slot: DownloadStorageSlot.a,
        reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
      );
      expect(future, isA<DownloadSlotSnapshotInspectionResult>());
      expect(future.slot, DownloadStorageSlot.a);
      expect(
        future.reason,
        DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
      );

      const corrupt = DownloadSlotSnapshotCorruptOrPartial(
        slot: DownloadStorageSlot.b,
        reason: DownloadSnapshotRejectionReason.checksumMismatch,
      );
      expect(corrupt, isA<DownloadSlotSnapshotInspectionResult>());
      expect(corrupt.slot, DownloadStorageSlot.b);
      expect(corrupt.reason, DownloadSnapshotRejectionReason.checksumMismatch);
    });

    test('implements equality and hashCode for every variant', () {
      const absent = DownloadSlotSnapshotAbsent(slot: DownloadStorageSlot.a);
      expect(
        absent,
        const DownloadSlotSnapshotAbsent(slot: DownloadStorageSlot.a),
      );
      expect(
        absent.hashCode,
        const DownloadSlotSnapshotAbsent(slot: DownloadStorageSlot.a).hashCode,
      );
      expect(
        absent,
        isNot(const DownloadSlotSnapshotAbsent(slot: DownloadStorageSlot.b)),
      );

      final envelope = SnapshotEnvelope(
        schemaVersion: 1,
        generation: 0,
        writtenAt: _writtenAt,
        checksumSha256: DownloadSnapshotChecksum.compute('{}'),
        canonicalPayloadJson: '{}',
      );
      final snapshot = _minimalSnapshot();
      final valid = DownloadSlotSnapshotValid(
        slot: DownloadStorageSlot.a,
        envelope: envelope,
        snapshot: snapshot,
      );
      expect(
        valid,
        DownloadSlotSnapshotValid(
          slot: DownloadStorageSlot.a,
          envelope: envelope,
          snapshot: snapshot,
        ),
      );
      expect(
        valid.hashCode,
        DownloadSlotSnapshotValid(
          slot: DownloadStorageSlot.a,
          envelope: envelope,
          snapshot: snapshot,
        ).hashCode,
      );
      expect(
        valid,
        isNot(
          DownloadSlotSnapshotValid(
            slot: DownloadStorageSlot.b,
            envelope: envelope,
            snapshot: snapshot,
          ),
        ),
      );
      expect(
        valid,
        isNot(
          DownloadSlotSnapshotValid(
            slot: DownloadStorageSlot.a,
            envelope: SnapshotEnvelope(
              schemaVersion: 1,
              generation: 1,
              writtenAt: _writtenAt,
              checksumSha256: envelope.checksumSha256,
              canonicalPayloadJson: envelope.canonicalPayloadJson,
            ),
            snapshot: snapshot,
          ),
        ),
      );
      expect(
        valid,
        isNot(
          DownloadSlotSnapshotValid(
            slot: DownloadStorageSlot.a,
            envelope: envelope,
            snapshot: _minimalSnapshot(generation: 1),
          ),
        ),
      );

      const future = DownloadSlotSnapshotFutureSchema(
        slot: DownloadStorageSlot.a,
        reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
      );
      expect(
        future,
        const DownloadSlotSnapshotFutureSchema(
          slot: DownloadStorageSlot.a,
          reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
        ),
      );
      expect(
        future.hashCode,
        const DownloadSlotSnapshotFutureSchema(
          slot: DownloadStorageSlot.a,
          reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
        ).hashCode,
      );
      expect(
        future,
        isNot(
          const DownloadSlotSnapshotFutureSchema(
            slot: DownloadStorageSlot.b,
            reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
          ),
        ),
      );
      expect(
        future,
        isNot(
          const DownloadSlotSnapshotFutureSchema(
            slot: DownloadStorageSlot.a,
            reason: DownloadSnapshotRejectionReason.malformedEnvelope,
          ),
        ),
      );

      const corrupt = DownloadSlotSnapshotCorruptOrPartial(
        slot: DownloadStorageSlot.b,
        reason: DownloadSnapshotRejectionReason.checksumMismatch,
      );
      expect(
        corrupt,
        const DownloadSlotSnapshotCorruptOrPartial(
          slot: DownloadStorageSlot.b,
          reason: DownloadSnapshotRejectionReason.checksumMismatch,
        ),
      );
      expect(
        corrupt.hashCode,
        const DownloadSlotSnapshotCorruptOrPartial(
          slot: DownloadStorageSlot.b,
          reason: DownloadSnapshotRejectionReason.checksumMismatch,
        ).hashCode,
      );
      expect(
        corrupt,
        isNot(
          const DownloadSlotSnapshotCorruptOrPartial(
            slot: DownloadStorageSlot.a,
            reason: DownloadSnapshotRejectionReason.checksumMismatch,
          ),
        ),
      );
      expect(
        corrupt,
        isNot(
          const DownloadSlotSnapshotCorruptOrPartial(
            slot: DownloadStorageSlot.b,
            reason: DownloadSnapshotRejectionReason.invalidPayload,
          ),
        ),
      );
    });

    test('preserves exact reason values', () {
      for (final reason in [
        DownloadSnapshotRejectionReason.malformedEnvelope,
        DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
        DownloadSnapshotRejectionReason.checksumMismatch,
        DownloadSnapshotRejectionReason.invalidPayload,
        DownloadSnapshotRejectionReason.generationMismatch,
      ]) {
        final future = DownloadSlotSnapshotFutureSchema(
          slot: DownloadStorageSlot.a,
          reason: reason,
        );
        expect(future.reason, reason);
        final corrupt = DownloadSlotSnapshotCorruptOrPartial(
          slot: DownloadStorageSlot.a,
          reason: reason,
        );
        expect(corrupt.reason, reason);
      }
    });

    test('toString is safe for every variant', () {
      const marker = 'SECRET_PAYLOAD_MARKER';
      final envelope = SnapshotEnvelope(
        schemaVersion: 1,
        generation: 7,
        writtenAt: _writtenAt,
        checksumSha256: DownloadSnapshotChecksum.compute(
          '{"marker":"$marker"}',
        ),
        canonicalPayloadJson: '{"marker":"$marker"}',
      );
      final snapshot = _minimalSnapshot(generation: 7);
      final valid = DownloadSlotSnapshotValid(
        slot: DownloadStorageSlot.a,
        envelope: envelope,
        snapshot: snapshot,
      );

      expect(valid.toString(), contains('DownloadSlotSnapshotValid'));
      expect(valid.toString(), contains('schemaVersion: 1'));
      expect(valid.toString(), isNot(contains(marker)));

      const absent = DownloadSlotSnapshotAbsent(slot: DownloadStorageSlot.a);
      expect(
        absent.toString(),
        'DownloadSlotSnapshotAbsent(slot: DownloadStorageSlot.a)',
      );

      const future = DownloadSlotSnapshotFutureSchema(
        slot: DownloadStorageSlot.b,
        reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
      );
      expect(
        future.toString(),
        'DownloadSlotSnapshotFutureSchema(slot: DownloadStorageSlot.b, '
        'reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion)',
      );
      expect(future.toString(), isNot(contains(marker)));

      const corrupt = DownloadSlotSnapshotCorruptOrPartial(
        slot: DownloadStorageSlot.b,
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
      expect(
        corrupt.toString(),
        'DownloadSlotSnapshotCorruptOrPartial(slot: DownloadStorageSlot.b, '
        'reason: DownloadSnapshotRejectionReason.malformedEnvelope)',
      );
      expect(corrupt.toString(), isNot(contains(marker)));
    });
  });

  group('DownloadSlotSnapshotInspector', () {
    test(
      'classifies an absent slot without invoking the deserializer',
      () async {
        const read = DownloadStorageSlotRead(slot: DownloadStorageSlot.a);
        final storage = _FakeDownloadStateStorage((_) => read);
        final calls = <String>[];
        final inspector = _inspectorWithCalls(storage, calls);

        final result = await inspector.inspect(DownloadStorageSlot.a);

        expect(
          result,
          const DownloadSlotSnapshotAbsent(slot: DownloadStorageSlot.a),
        );
        expect(calls, isEmpty);
        expect(storage.readSlots, [DownloadStorageSlot.a]);
        expect(storage.writeCalls, 0);
      },
    );

    test(
      'treats an empty non-null string as present corrupt content',
      () async {
        const read = DownloadStorageSlotRead(
          slot: DownloadStorageSlot.b,
          serializedEnvelope: '',
        );
        final storage = _FakeDownloadStateStorage((_) => read);
        final calls = <String>[];
        final inspector = _inspectorWithCalls(storage, calls);

        final result = await inspector.inspect(DownloadStorageSlot.b);

        expect(
          result,
          const DownloadSlotSnapshotCorruptOrPartial(
            slot: DownloadStorageSlot.b,
            reason: DownloadSnapshotRejectionReason.malformedEnvelope,
          ),
        );
        expect(calls, ['']);
        expect(storage.readSlots, [DownloadStorageSlot.b]);
        expect(storage.writeCalls, 0);
      },
    );

    test('classifies a valid snapshot and preserves decoded data', () async {
      final snapshot = _minimalSnapshot();
      final envelopeJson = _validEnvelopeFor(snapshot);
      final payload = DownloadSnapshotV1Codec.encode(snapshot);
      final expectedEnvelope = SnapshotEnvelope(
        schemaVersion: 1,
        generation: 0,
        writtenAt: _writtenAt,
        checksumSha256: DownloadSnapshotChecksum.compute(payload),
        canonicalPayloadJson: payload,
      );
      final storage = _FakeDownloadStateStorage(
        (_) => DownloadStorageSlotRead(
          slot: DownloadStorageSlot.a,
          serializedEnvelope: envelopeJson,
        ),
      );
      final calls = <String>[];
      final inspector = _inspectorWithCalls(storage, calls);

      final result = await inspector.inspect(DownloadStorageSlot.a);

      expect(
        result,
        DownloadSlotSnapshotValid(
          slot: DownloadStorageSlot.a,
          envelope: expectedEnvelope,
          snapshot: snapshot,
        ),
      );
      expect(calls, [envelopeJson]);
      expect(storage.readSlots, [DownloadStorageSlot.a]);
      expect(storage.writeCalls, 0);
    });

    test('classifies unsupported schema as future schema', () async {
      final envelope = CanonicalJsonWriter.encode(<String, Object?>{
        'schemaVersion': 2,
        'futurePayload': <String, Object?>{'x': 1},
      });
      final storage = _FakeDownloadStateStorage(
        (_) => DownloadStorageSlotRead(
          slot: DownloadStorageSlot.b,
          serializedEnvelope: envelope,
        ),
      );
      final calls = <String>[];
      final inspector = _inspectorWithCalls(storage, calls);

      final result = await inspector.inspect(DownloadStorageSlot.b);

      expect(
        result,
        const DownloadSlotSnapshotFutureSchema(
          slot: DownloadStorageSlot.b,
          reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
        ),
      );
      expect(calls, [envelope]);
      expect(storage.readSlots, [DownloadStorageSlot.b]);
      expect(storage.writeCalls, 0);
    });

    test('classifies malformedEnvelope as corrupt or partial', () async {
      await _expectCorruptClassification(
        slot: DownloadStorageSlot.a,
        envelope: '{',
        reason: DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    });

    test('classifies checksumMismatch as corrupt or partial', () async {
      final payload = DownloadSnapshotV1Codec.encode(_minimalSnapshot());
      final envelope = _envelopeJson(
        canonicalPayloadJson: payload,
        checksumSha256: _wrongChecksumFor(payload),
      );

      await _expectCorruptClassification(
        slot: DownloadStorageSlot.a,
        envelope: envelope,
        reason: DownloadSnapshotRejectionReason.checksumMismatch,
      );
    });

    test('classifies invalidPayload as corrupt or partial', () async {
      final envelope = _envelopeJson(canonicalPayloadJson: '{}');

      await _expectCorruptClassification(
        slot: DownloadStorageSlot.b,
        envelope: envelope,
        reason: DownloadSnapshotRejectionReason.invalidPayload,
      );
    });

    test('classifies generationMismatch as corrupt or partial', () async {
      final payload = DownloadSnapshotV1Codec.encode(
        _minimalSnapshot(generation: 1),
      );
      final envelope = _envelopeJson(
        canonicalPayloadJson: payload,
        generation: 2,
      );

      await _expectCorruptClassification(
        slot: DownloadStorageSlot.a,
        envelope: envelope,
        reason: DownloadSnapshotRejectionReason.generationMismatch,
      );
    });

    test('propagates storage read errors without deserializing', () async {
      final error = StateError('storage read failed');
      final storage = _FakeDownloadStateStorage((_) => throw error);
      final calls = <String>[];
      final inspector = _inspectorWithCalls(storage, calls);

      await expectLater(
        inspector.inspect(DownloadStorageSlot.a),
        throwsA(same(error)),
      );
      expect(calls, isEmpty);
      expect(storage.readSlots, [DownloadStorageSlot.a]);
      expect(storage.writeCalls, 0);
    });

    test(
      'throws StateError on mismatched returned slot before deserializing',
      () async {
        final envelope = _validEnvelopeFor(_minimalSnapshot());
        final storage = _FakeDownloadStateStorage(
          (_) => DownloadStorageSlotRead(
            slot: DownloadStorageSlot.b,
            serializedEnvelope: envelope,
          ),
        );
        final calls = <String>[];
        final inspector = _inspectorWithCalls(storage, calls);

        await expectLater(
          inspector.inspect(DownloadStorageSlot.a),
          throwsA(isA<StateError>()),
        );
        expect(calls, isEmpty);
        expect(storage.readSlots, [DownloadStorageSlot.a]);
        expect(storage.writeCalls, 0);
      },
    );
  });
}
