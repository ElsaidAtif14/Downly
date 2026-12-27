import 'dart:convert';

import 'package:downly/features/download_engine/data/persistence/models/download_capability_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_engine_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_record.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_store_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/snapshot_envelope.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/canonical_json_writer.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/canonical_utc_timestamp.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_checksum.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_deserialization_result.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_rejection_reason.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_serialization_result.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_serializer.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_v1_codec.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/serialized_download_snapshot.dart';
import 'package:downly/features/download_engine/domain/entities/download_destination.dart';
import 'package:downly/features/download_engine/domain/entities/download_failure.dart';
import 'package:downly/features/download_engine/domain/entities/download_queue_state.dart';
import 'package:downly/features/download_engine/domain/entities/download_retry_deadline.dart';
import 'package:downly/features/download_engine/domain/enums/download_phase.dart';
import 'package:downly/features/download_engine/domain/enums/download_status.dart';
import 'package:downly/features/download_engine/domain/values/download_numeric_limits.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

const _reference = '0123456789abcdef0123456789abcdef';
const _maxSafeText = '9007199254740991';
const _v1EnvelopeKeys = <String>{
  'canonicalPayloadJson',
  'checksumSha256',
  'generation',
  'schemaVersion',
  'writtenAt',
};
const _minimalPayload =
    '{"engineSnapshot":{"queueState":{"isPaused":false,'
    '"orderedTaskIds":[],"retryDeadlines":[],"revision":0,'
    '"updatedAt":"2026-01-01T00:00:00.000000Z"},"records":[]},'
    '"generation":0}';
const _minimalChecksum =
    '0f9d010908ab2e7729fe766d8c29d8906060c651a94dbdfec2613c426d43358b';
const _minimalEnvelope =
    r'{"canonicalPayloadJson":"{\"engineSnapshot\":{\"queueState\":{\"isPaused\":false,\"orderedTaskIds\":[],\"retryDeadlines\":[],\"revision\":0,\"updatedAt\":\"2026-01-01T00:00:00.000000Z\"},\"records\":[]},\"generation\":0}","checksumSha256":"0f9d010908ab2e7729fe766d8c29d8906060c651a94dbdfec2613c426d43358b","generation":0,"schemaVersion":1,"writtenAt":"2026-01-02T03:04:05.123456Z"}';

final _createdAt = DateTime.utc(2026, 1, 1, 12, 0, 0, 123, 456);
final _updatedAt = DateTime.utc(2026, 1, 2, 3, 4, 5, 654, 321);
final _writtenAt = DateTime.utc(2026, 1, 2, 3, 4, 5, 123, 456);

DownloadTaskRecord _record({
  String id = 'task-1',
  String sourceUrlReference = _reference,
  DownloadDestination? destination,
  String? title = 'Clip',
  String? fileName = 'clip.mp4',
  DownloadStatus status = DownloadStatus.queued,
  DownloadPhase? phase,
  String receivedBytes = '0',
  String? totalBytes,
  DownloadCapabilitySnapshot? capabilitySnapshot,
  int retryCount = 0,
  DownloadFailure? failure,
  int revision = 0,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final created = createdAt ?? _createdAt;
  return DownloadTaskRecord(
    id: id,
    sourceUrlReference: sourceUrlReference,
    destination:
        destination ??
        DownloadDestination(
          reference: 'app://downloads',
          displayName: 'Downloads',
        ),
    title: title,
    fileName: fileName,
    status: status,
    phase: phase,
    receivedBytes: receivedBytes,
    totalBytes: totalBytes,
    capabilitySnapshot: capabilitySnapshot,
    retryCount: retryCount,
    failure: failure,
    revision: revision,
    createdAt: created,
    updatedAt: updatedAt ?? created,
  );
}

DownloadQueueState _queueState({
  int revision = 0,
  bool isPaused = false,
  List<String> orderedTaskIds = const <String>[],
  List<DownloadRetryDeadline> retryDeadlines = const <DownloadRetryDeadline>[],
  DateTime? updatedAt,
}) {
  return DownloadQueueState(
    revision: revision,
    isPaused: isPaused,
    orderedTaskIds: orderedTaskIds,
    retryDeadlines: retryDeadlines,
    updatedAt: updatedAt ?? _createdAt,
  );
}

DownloadTaskStoreSnapshot _snapshot({
  int generation = 0,
  List<DownloadTaskRecord> records = const <DownloadTaskRecord>[],
  DownloadQueueState? queueState,
}) {
  return DownloadTaskStoreSnapshot(
    generation: generation,
    engineSnapshot: DownloadEngineSnapshot(
      records: records,
      queueState: queueState ?? _queueState(),
    ),
  );
}

DownloadTaskStoreSnapshot _minimalSnapshot({int generation = 0}) {
  return _snapshot(
    generation: generation,
    queueState: _queueState(updatedAt: DateTime.utc(2026, 1, 1)),
  );
}

DownloadTaskStoreSnapshot _representativeSnapshot() {
  final eventually = DownloadRetryDeadline(
    taskId: 'task-1',
    nextRetryAt: DateTime.utc(2025, 12, 31, 23, 59, 59, 999, 999),
  );
  final stale = DownloadRetryDeadline(
    taskId: 'deleted-task',
    nextRetryAt: DateTime.utc(2024, 5, 6, 7, 8, 9, 10, 20),
  );
  return _snapshot(
    generation: 42,
    records: [
      _record(
        id: 'task-1',
        title: 'Clip',
        fileName: 'clip.mp4',
        capabilitySnapshot: const DownloadCapabilitySnapshot(
          canPause: true,
          canResume: false,
          supportsRangeRequests: true,
        ),
        receivedBytes: '123',
        totalBytes: '456',
        retryCount: 2,
        revision: 5,
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
      _record(
        id: 'task-2',
        title: null,
        fileName: null,
        status: DownloadStatus.downloading,
        phase: DownloadPhase.transferring,
        receivedBytes: '42',
        totalBytes: null,
        revision: 1,
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
      _record(
        id: 'task-3',
        status: DownloadStatus.failed,
        failure: DownloadFailure.http(503, message: 'Service unavailable'),
        retryCount: 1,
        revision: 3,
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
      _record(
        id: 'task-4',
        status: DownloadStatus.paused,
        receivedBytes: '10',
        totalBytes: '100',
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
      _record(
        id: 'task-5',
        status: DownloadStatus.completed,
        receivedBytes: '100',
        totalBytes: '100',
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
    ],
    queueState: _queueState(
      revision: 7,
      isPaused: true,
      orderedTaskIds: ['task-1'],
      retryDeadlines: [eventually, stale],
      updatedAt: DateTime.utc(2026, 1, 2, 3, 4, 5, 6, 7),
    ),
  );
}

Object? _toMutableJson(Object? value) {
  if (value is Map) {
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) {
        throw StateError('Test JSON contains a non-string key.');
      }
      result[key] = _toMutableJson(entry.value);
    }
    return result;
  }
  if (value is List) {
    return value.map(_toMutableJson).toList();
  }
  return value;
}

Map<String, Object?> _envelopeMap(String envelope) {
  return _toMutableJson(jsonDecode(envelope)) as Map<String, Object?>;
}

String _mutateEnvelope(void Function(Map<String, Object?> root) mutation) {
  final root = _envelopeMap(_minimalEnvelope);
  mutation(root);
  return CanonicalJsonWriter.encode(root);
}

String _envelopeJsonForPayload(
  String payload, {
  int generation = 0,
  int schemaVersion = 1,
  String writtenAt = '2026-01-02T03:04:05.123456Z',
  String? checksumSha256,
}) {
  return CanonicalJsonWriter.encode(<String, Object?>{
    'canonicalPayloadJson': payload,
    'checksumSha256':
        checksumSha256 ?? DownloadSnapshotChecksum.compute(payload),
    'generation': generation,
    'schemaVersion': schemaVersion,
    'writtenAt': writtenAt,
  });
}

String _pausedRecordPayload({String? title, String? fileName}) {
  return DownloadSnapshotV1Codec.encode(
    _snapshot(
      records: [
        _record(
          id: 'task-1',
          title: title,
          fileName: fileName,
          status: DownloadStatus.paused,
        ),
      ],
      queueState: _queueState(orderedTaskIds: const []),
    ),
  );
}

DownloadSnapshotSerializationSucceeded _expectSerializationSucceeded(
  DownloadSnapshotSerializationResult result,
) {
  expect(result, isA<DownloadSnapshotSerializationSucceeded>());
  return result as DownloadSnapshotSerializationSucceeded;
}

SerializedDownloadSnapshot _serializeSuccess(
  DownloadTaskStoreSnapshot snapshot, {
  DateTime? writtenAt,
}) {
  final success = _expectSerializationSucceeded(
    DownloadSnapshotSerializer.serialize(
      snapshot,
      writtenAt: writtenAt ?? _writtenAt,
    ),
  );
  return success.serializedSnapshot;
}

DownloadSnapshotDeserializationSucceeded _expectDeserializationSucceeded(
  DownloadSnapshotDeserializationResult result,
) {
  expect(result, isA<DownloadSnapshotDeserializationSucceeded>());
  return result as DownloadSnapshotDeserializationSucceeded;
}

void _expectSerializationRejected(
  DownloadSnapshotSerializationResult result,
  DownloadSnapshotRejectionReason reason,
) {
  expect(result, isA<DownloadSnapshotSerializationRejected>());
  final rejected = result as DownloadSnapshotSerializationRejected;
  expect(rejected.reason, reason);
  expect(result.toString(), contains(reason.name));
}

void _expectDeserializationRejected(
  String input,
  DownloadSnapshotRejectionReason reason, {
  String? reasonMessage,
}) {
  final result = DownloadSnapshotSerializer.deserialize(input);
  expect(
    result,
    isA<DownloadSnapshotDeserializationRejected>(),
    reason: reasonMessage ?? 'input must be rejected: $input',
  );
  final rejected = result as DownloadSnapshotDeserializationRejected;
  expect(
    rejected.reason,
    reason,
    reason: reasonMessage ?? 'unexpected rejection for input: $input',
  );
}

void main() {
  group('serialization', () {
    test('produces the exact canonical envelope for the minimal snapshot', () {
      final serialized = _serializeSuccess(_minimalSnapshot());

      expect(serialized.serializedEnvelope, _minimalEnvelope);
      expect(serialized.envelope, isA<SnapshotEnvelope>());
      expect(serialized.envelope.schemaVersion, 1);
      expect(
        serialized.envelope.schemaVersion,
        DownloadSnapshotV1Codec.schemaVersion,
      );
      expect(serialized.envelope.generation, 0);
      expect(serialized.envelope.writtenAt, _writtenAt);
      expect(serialized.envelope.canonicalPayloadJson, _minimalPayload);
      expect(serialized.envelope.checksumSha256, _minimalChecksum);

      final root = _envelopeMap(serialized.serializedEnvelope);
      expect(root.keys.toList(), [
        'canonicalPayloadJson',
        'checksumSha256',
        'generation',
        'schemaVersion',
        'writtenAt',
      ]);
      expect(root.keys.toSet(), _v1EnvelopeKeys);
      expect(root['canonicalPayloadJson'], isA<String>());
      expect(root['canonicalPayloadJson'], _minimalPayload);
      expect(root['checksumSha256'], _minimalChecksum);
      expect(root['generation'], 0);
      expect(root['schemaVersion'], 1);
      expect(root['writtenAt'], '2026-01-02T03:04:05.123456Z');
      expect(
        DownloadSnapshotChecksum.compute(
          root['canonicalPayloadJson']! as String,
        ),
        root['checksumSha256'],
      );
      expect(root['canonicalPayloadJson'], isNot(isA<Map>()));

      final envelope = serialized.serializedEnvelope;
      expect(CanonicalJsonWriter.encode(jsonDecode(envelope)), envelope);
      expect(envelope.contains('\n'), isFalse);
      expect(envelope.endsWith('\n'), isFalse);
      expect(envelope.codeUnitAt(0), isNot(0xFEFF));
      expect(envelope.contains(' '), isFalse);
    });

    test('round-trips a representative snapshot deterministically', () {
      final snapshot = _representativeSnapshot();
      final first = _serializeSuccess(snapshot);
      final second = _serializeSuccess(snapshot);

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(
        CanonicalJsonWriter.encode(jsonDecode(first.serializedEnvelope)),
        first.serializedEnvelope,
      );

      final decoded = _expectDeserializationSucceeded(
        DownloadSnapshotSerializer.deserialize(first.serializedEnvelope),
      );
      expect(decoded.envelope, first.envelope);
      expect(decoded.snapshot, snapshot);
      expect(decoded.snapshot.hashCode, snapshot.hashCode);
      expect(
        _serializeSuccess(
          decoded.snapshot,
          writtenAt: first.envelope.writtenAt,
        ).serializedEnvelope,
        first.serializedEnvelope,
      );
    });

    test('changes only writtenAt when writtenAt changes', () {
      final snapshot = _representativeSnapshot();
      final first = _serializeSuccess(
        snapshot,
        writtenAt: DateTime.utc(2026, 1, 2, 3, 4, 5, 123, 456),
      );
      final second = _serializeSuccess(
        snapshot,
        writtenAt: DateTime.utc(2030, 6, 7, 8, 9, 10, 11, 12),
      );

      final firstRoot = _envelopeMap(first.serializedEnvelope);
      final secondRoot = _envelopeMap(second.serializedEnvelope);
      expect(firstRoot['writtenAt'], '2026-01-02T03:04:05.123456Z');
      expect(secondRoot['writtenAt'], '2030-06-07T08:09:10.011012Z');
      for (final key in _v1EnvelopeKeys.difference({'writtenAt'})) {
        expect(secondRoot[key], firstRoot[key], reason: 'field $key');
      }
      expect(
        second.envelope.canonicalPayloadJson,
        first.envelope.canonicalPayloadJson,
      );
      expect(second.envelope.checksumSha256, first.envelope.checksumSha256);
      expect(second.serializedEnvelope, isNot(first.serializedEnvelope));
    });

    test('escapes quotes, backslashes, control characters, and Unicode', () {
      final snapshot = _snapshot(
        records: [
          _record(
            id: 'tâche-1',
            destination: DownloadDestination(
              reference: 'app://téléchargements',
              displayName: 'Téléchargements',
            ),
            title: 'Café "quoted" \\ 😀',
            fileName: 'vidéo.mp4',
            status: DownloadStatus.failed,
            failure: DownloadFailure.permanent(
              code: 'erreur',
              message: 'Échec "quote" \\\nligne',
            ),
          ),
        ],
      );

      final serialized = _serializeSuccess(snapshot);
      final root = _envelopeMap(serialized.serializedEnvelope);
      final payload = root['canonicalPayloadJson']! as String;

      expect(payload, serialized.envelope.canonicalPayloadJson);
      expect(payload, isNot(contains('\n')));
      expect(payload, contains(r'\n'));
      expect(payload, contains('Café'));
      expect(payload, contains('😀'));
      expect(payload, contains(r'\"quoted\"'));
      expect(payload, contains(r'\\'));
      expect(root['checksumSha256'], DownloadSnapshotChecksum.compute(payload));
      expect(serialized.serializedEnvelope, contains('Café'));
      expect(serialized.serializedEnvelope, contains('téléchargements'));

      final decoded = _expectDeserializationSucceeded(
        DownloadSnapshotSerializer.deserialize(serialized.serializedEnvelope),
      );
      expect(decoded.snapshot, snapshot);
      expect(decoded.snapshot.records.single.title, 'Café "quoted" \\ 😀');
      expect(
        decoded.snapshot.records.single.failure!.message,
        'Échec "quote" \\\nligne',
      );
    });

    test('accepts timestamp and numeric boundaries', () {
      final maxSnapshot = _snapshot(
        generation: DownloadNumericLimits.maxSafeInteger,
        records: [
          _record(
            id: 'task-max',
            title: null,
            fileName: null,
            receivedBytes: _maxSafeText,
            totalBytes: _maxSafeText,
            retryCount: DownloadNumericLimits.maxSafeInteger,
            revision: DownloadNumericLimits.maxSafeInteger,
            createdAt: DateTime.utc(0),
            updatedAt: DateTime.utc(9999, 12, 31, 23, 59, 59, 999, 999),
          ),
        ],
        queueState: _queueState(
          revision: DownloadNumericLimits.maxSafeInteger,
          orderedTaskIds: ['task-max'],
          retryDeadlines: [
            DownloadRetryDeadline(
              taskId: 'task-max',
              nextRetryAt: DateTime.utc(9999, 12, 31, 23, 59, 59, 999, 999),
            ),
          ],
          updatedAt: DateTime.utc(0),
        ),
      );

      for (final writtenAt in [
        DateTime.utc(0, 1, 1, 0, 0, 0, 0, 1),
        DateTime.utc(9999, 12, 31, 23, 59, 59, 999, 999),
      ]) {
        final serialized = _serializeSuccess(maxSnapshot, writtenAt: writtenAt);
        expect(serialized.envelope.writtenAt, writtenAt);
        final root = _envelopeMap(serialized.serializedEnvelope);
        expect(root['writtenAt'], CanonicalUtcTimestamp.formatUtc(writtenAt));
        expect(root['generation'], DownloadNumericLimits.maxSafeInteger);
        expect(root['schemaVersion'], 1);

        final decoded = _expectDeserializationSucceeded(
          DownloadSnapshotSerializer.deserialize(serialized.serializedEnvelope),
        );
        expect(decoded.envelope.writtenAt, writtenAt);
        expect(decoded.snapshot, maxSnapshot);
      }
    });

    test('does not leak or persist the source URL', () {
      const secretUrl =
          'https://cdn.example.com/private/video.mp4?token=SECRET';
      final task = testTask(
        id: 'task-secret',
        request: testRequest(
          url: secretUrl,
          title: 'Clip',
          fileName: 'clip.mp4',
        ),
        capabilities: fullCapabilities,
      );
      final record = DownloadTaskRecord.fromTask(
        task,
        sourceUrlReference: _reference,
      );
      final snapshot = _snapshot(
        records: [record],
        queueState: _queueState(orderedTaskIds: ['task-secret']),
      );

      final serialized = _serializeSuccess(snapshot);
      final envelope = serialized.serializedEnvelope;
      expect(envelope, isNot(contains('https://')));
      expect(envelope, isNot(contains('cdn.example.com')));
      expect(envelope, isNot(contains('SECRET')));
      expect(envelope, contains(_reference));
      expect(envelope, isNot(contains('"sourceUrl"')));
      expect(envelope, isNot(contains('"sourceUri"')));
      expect(
        serialized.envelope.canonicalPayloadJson,
        isNot(contains(secretUrl)),
      );

      final decoded = _expectDeserializationSucceeded(
        DownloadSnapshotSerializer.deserialize(envelope),
      );
      expect(decoded.snapshot, snapshot);
      expect(decoded.snapshot.records.single.sourceUrlReference, _reference);
    });

    test('does not mutate input collections', () {
      final snapshot = _representativeSnapshot();
      final recordIds = snapshot.records.map((record) => record.id).toList();
      final orderedIds = snapshot.queueState.orderedTaskIds.toList();
      final deadlines = snapshot.queueState.retryDeadlines.toList();

      _serializeSuccess(snapshot);

      expect(snapshot.records.map((record) => record.id), recordIds);
      expect(snapshot.queueState.orderedTaskIds, orderedIds);
      expect(snapshot.queueState.retryDeadlines, deadlines);
    });

    test('rejects non-UTC and out-of-range writtenAt values', () {
      for (final invalidWrittenAt in [
        DateTime(2026, 1, 1),
        DateTime.utc(-1),
        DateTime.utc(10000),
      ]) {
        final result = DownloadSnapshotSerializer.serialize(
          _minimalSnapshot(),
          writtenAt: invalidWrittenAt,
        );
        _expectSerializationRejected(
          result,
          DownloadSnapshotRejectionReason.invalidWrittenAt,
        );
        expect(result, isNot(isA<DownloadSnapshotSerializationSucceeded>()));
      }
    });

    test('rejects unrepresentable snapshots without partial output', () {
      final invalidSnapshots = <DownloadTaskStoreSnapshot>[
        _snapshot(
          records: [_record(status: DownloadStatus.paused, title: ' Clip')],
        ),
        _snapshot(
          records: [
            _record(status: DownloadStatus.paused, fileName: 'dir/clip.mp4'),
          ],
        ),
        _snapshot(
          records: [
            _record(
              status: DownloadStatus.paused,
              createdAt: DateTime.utc(10000),
            ),
          ],
        ),
        _snapshot(queueState: _queueState(updatedAt: DateTime.utc(10000))),
        _snapshot(
          queueState: _queueState(
            retryDeadlines: [
              DownloadRetryDeadline(
                taskId: 'task-x',
                nextRetryAt: DateTime.utc(10000),
              ),
            ],
          ),
        ),
        _snapshot(
          records: [
            _record(status: DownloadStatus.paused, title: 'Clip\uD800'),
          ],
        ),
      ];

      for (final snapshot in invalidSnapshots) {
        final result = DownloadSnapshotSerializer.serialize(
          snapshot,
          writtenAt: _writtenAt,
        );
        _expectSerializationRejected(
          result,
          DownloadSnapshotRejectionReason.unrepresentableSnapshot,
        );
        expect(result, isNot(isA<DownloadSnapshotSerializationSucceeded>()));
        expect(
          result.toString(),
          'DownloadSnapshotSerializationRejected('
          'reason: DownloadSnapshotRejectionReason.unrepresentableSnapshot)',
        );
      }
    });

    test('validates writtenAt before snapshot representability', () {
      final invalidSnapshot = _snapshot(
        records: [_record(status: DownloadStatus.paused, title: ' Clip')],
      );
      final result = DownloadSnapshotSerializer.serialize(
        invalidSnapshot,
        writtenAt: DateTime.utc(10000),
      );
      _expectSerializationRejected(
        result,
        DownloadSnapshotRejectionReason.invalidWrittenAt,
      );
    });
  });

  group('deserialization', () {
    test('accepts an independent canonical envelope fixture', () {
      final result = _expectDeserializationSucceeded(
        DownloadSnapshotSerializer.deserialize(_minimalEnvelope),
      );

      expect(result.envelope.schemaVersion, 1);
      expect(result.envelope.generation, 0);
      expect(result.envelope.writtenAt, _writtenAt);
      expect(result.envelope.checksumSha256, _minimalChecksum);
      expect(result.envelope.canonicalPayloadJson, _minimalPayload);
      expect(result.snapshot, _minimalSnapshot());
      expect(
        _serializeSuccess(result.snapshot).serializedEnvelope,
        _minimalEnvelope,
      );
    });

    test('rejects empty, malformed, truncated, and noncanonical input', () {
      final reversedRoot = StringBuffer('{');
      final rootEntries = _envelopeMap(_minimalEnvelope).entries.toList();
      for (var index = rootEntries.length - 1; index >= 0; index--) {
        final entry = rootEntries[index];
        reversedRoot
          ..write(jsonEncode(entry.key))
          ..write(':')
          ..write(jsonEncode(entry.value));
        if (index > 0) reversedRoot.write(',');
      }
      reversedRoot.write('}');

      final duplicateRootKey = _minimalEnvelope.replaceFirst(
        '"generation":0,',
        '"generation":0,"generation":0,',
      );
      expect(duplicateRootKey, isNot(_minimalEnvelope));

      final escapedKey = _minimalEnvelope.replaceFirst(
        '"canonicalPayloadJson"',
        r'"\u0063anonicalPayloadJson"',
      );
      expect(escapedKey, isNot(_minimalEnvelope));

      final invalid = <String>[
        '',
        ' ',
        '{',
        'not json',
        '$_minimalEnvelope{}',
        '$_minimalEnvelope x',
        ' $_minimalEnvelope',
        '$_minimalEnvelope ',
        '$_minimalEnvelope\n',
        '\uFEFF$_minimalEnvelope',
        _minimalEnvelope.replaceFirst(':', ': '),
        reversedRoot.toString(),
        duplicateRootKey,
        escapedKey,
        '[]',
        'null',
        'true',
        '1',
        '"text"',
        '{}',
      ];

      for (final input in invalid) {
        _expectDeserializationRejected(
          input,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }
    });

    test('rejects missing and unknown V1 envelope keys', () {
      for (final key in _v1EnvelopeKeys) {
        final envelope = _mutateEnvelope((root) => root.remove(key));
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
          reasonMessage: 'missing key $key',
        );
      }

      for (final extra in <String, Object?>{
        'extra': true,
        'sourceUrl': 'https://example.com/private.mp4',
      }.entries) {
        final envelope = _mutateEnvelope(
          (root) => root[extra.key] = extra.value,
        );
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
          reasonMessage: 'unknown key ${extra.key}',
        );
      }
    });

    test('rejects malformed schemaVersion values', () {
      for (final invalid in <Object?>['1', null, true, [], {}, 0, -1]) {
        final envelope = _mutateEnvelope(
          (root) => root['schemaVersion'] = invalid,
        );
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }

      for (final raw in <String>['1.0', '1e0', '-0', '9007199254740992']) {
        final envelope = _minimalEnvelope.replaceFirst(
          '"schemaVersion":1',
          '"schemaVersion":$raw',
        );
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }

      final missingSchemaVersion = _mutateEnvelope(
        (root) => root.remove('schemaVersion'),
      );
      _expectDeserializationRejected(
        missingSchemaVersion,
        DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    });

    test('rejects malformed generation values', () {
      for (final invalid in <Object?>[null, '0', true, [], {}, -1]) {
        final envelope = _mutateEnvelope(
          (root) => root['generation'] = invalid,
        );
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }

      for (final raw in <String>['-0', '1.0', '1e0', '9007199254740992']) {
        final envelope = _minimalEnvelope.replaceFirst(
          '"generation":0',
          '"generation":$raw',
        );
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }
    });

    test('rejects malformed writtenAt values', () {
      final invalidValues = <Object?>[
        null,
        1,
        true,
        [],
        {},
        '',
        '2026-01-02T03:04:05.123456+00:00',
        '2026-01-02T03:04:05.123456z',
        '2026-01-02T03:04:05Z',
        '2026-01-02T03:04:05.123Z',
        '2026-01-02T03:04:05.1234567Z',
        '2026-02-30T00:00:00.000000Z',
        '2026-01-02T24:00:00.000000Z',
        '2026-01-02T03:04:60.000000Z',
      ];
      for (final invalid in invalidValues) {
        final envelope = _mutateEnvelope((root) => root['writtenAt'] = invalid);
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }
    });

    test('rejects malformed checksum formats as malformed envelopes', () {
      final invalidValues = <Object?>[
        null,
        1,
        true,
        [],
        {},
        '',
        'a' * 63,
        'a' * 65,
        _minimalChecksum.toUpperCase(),
        'g' * 64,
        ' ${_minimalChecksum.substring(0, 63)}',
      ];
      for (final invalid in invalidValues) {
        final envelope = _mutateEnvelope(
          (root) => root['checksumSha256'] = invalid,
        );
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }
    });

    test('rejects malformed canonicalPayloadJson field values', () {
      final invalidValues = <Object?>[null, 1, true, [], {}, ''];
      for (final invalid in invalidValues) {
        final envelope = _mutateEnvelope(
          (root) => root['canonicalPayloadJson'] = invalid,
        );
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      }

      final nestedObjectEnvelope = _mutateEnvelope(
        (root) =>
            root['canonicalPayloadJson'] = <String, Object?>{'generation': 0},
      );
      _expectDeserializationRejected(
        nestedObjectEnvelope,
        DownloadSnapshotRejectionReason.malformedEnvelope,
      );
    });

    test(
      'rejects unsupported future schema versions before V1 shape checks',
      () {
        final futureV1Shape = _mutateEnvelope(
          (root) => root['schemaVersion'] = 2,
        );
        final futureMaxSafe = _mutateEnvelope(
          (root) =>
              root['schemaVersion'] = DownloadNumericLimits.maxSafeInteger,
        );
        final futureMinimal = CanonicalJsonWriter.encode(<String, Object?>{
          'schemaVersion': 2,
          'futurePayload': <String, Object?>{'x': 1},
        });
        final futureInvalidFields = CanonicalJsonWriter.encode(
          <String, Object?>{
            'checksumSha256': 'not-a-checksum',
            'schemaVersion': 99,
            'writtenAt': 'not-a-timestamp',
          },
        );

        for (final envelope in [
          futureV1Shape,
          futureMaxSafe,
          futureMinimal,
          futureInvalidFields,
        ]) {
          _expectDeserializationRejected(
            envelope,
            DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
          );
        }

        final noncanonicalFuture = '{"schemaVersion": 2}';
        _expectDeserializationRejected(
          noncanonicalFuture,
          DownloadSnapshotRejectionReason.malformedEnvelope,
        );
      },
    );

    test('distinguishes checksum mismatch from malformed checksum format', () {
      final wrongChecksum = _minimalChecksum == '0' * 64 ? '1' * 64 : '0' * 64;
      final checksumChanged = _mutateEnvelope(
        (root) => root['checksumSha256'] = wrongChecksum,
      );
      _expectDeserializationRejected(
        checksumChanged,
        DownloadSnapshotRejectionReason.checksumMismatch,
      );

      final changedPayload = _minimalPayload.replaceFirst(
        '"generation":0}',
        '"generation":1}',
      );
      expect(changedPayload, isNot(_minimalPayload));
      final payloadChanged = _mutateEnvelope(
        (root) => root['canonicalPayloadJson'] = changedPayload,
      );
      _expectDeserializationRejected(
        payloadChanged,
        DownloadSnapshotRejectionReason.checksumMismatch,
      );

      final invalidPayloadWithStaleChecksum = _mutateEnvelope(
        (root) => root['canonicalPayloadJson'] = '{',
      );
      _expectDeserializationRejected(
        invalidPayloadWithStaleChecksum,
        DownloadSnapshotRejectionReason.checksumMismatch,
      );
    });

    test('rejects canonical invalid payloads when checksum matches', () {
      final canonicalMinimalRoot =
          _toMutableJson(jsonDecode(_minimalPayload)) as Map<String, Object?>;
      final rootWithSchemaVersion = <String, Object?>{
        ...canonicalMinimalRoot,
        'schemaVersion': 1,
      };
      final negativeGenerationRoot =
          _toMutableJson(jsonDecode(_minimalPayload)) as Map<String, Object?>;
      negativeGenerationRoot['generation'] = -1;

      final recordPayload = _pausedRecordPayload();
      final recordRoot =
          _toMutableJson(jsonDecode(recordPayload)) as Map<String, Object?>;
      final records =
          (recordRoot['engineSnapshot']! as Map<String, Object?>)['records']!
              as List<Object?>;
      final record = records.single! as Map<String, Object?>;
      record['title'] = ' Clip';
      final invalidTitlePayload = CanonicalJsonWriter.encode(recordRoot);

      final duplicatePayloadKey = _minimalPayload.replaceFirst(
        '"generation":0}',
        '"generation":0,"generation":0}',
      );
      expect(duplicatePayloadKey, isNot(_minimalPayload));

      final invalidPayloads = <String>[
        '{',
        ' $_minimalPayload',
        '{"generation":0}',
        CanonicalJsonWriter.encode(rootWithSchemaVersion),
        CanonicalJsonWriter.encode(negativeGenerationRoot),
        duplicatePayloadKey,
        invalidTitlePayload,
      ];

      for (final payload in invalidPayloads) {
        final envelope = _envelopeJsonForPayload(payload);
        _expectDeserializationRejected(
          envelope,
          DownloadSnapshotRejectionReason.invalidPayload,
          reasonMessage: 'payload must be rejected as invalidPayload: $payload',
        );
      }
    });

    test('rejects envelope and payload generation mismatches', () {
      final payloadGeneration1 = DownloadSnapshotV1Codec.encode(
        _minimalSnapshot(generation: 1),
      );
      final envelope = _envelopeJsonForPayload(
        payloadGeneration1,
        generation: 2,
      );
      _expectDeserializationRejected(
        envelope,
        DownloadSnapshotRejectionReason.generationMismatch,
      );

      final reverseEnvelope = _envelopeJsonForPayload(
        _minimalPayload,
        generation: 2,
      );
      _expectDeserializationRejected(
        reverseEnvelope,
        DownloadSnapshotRejectionReason.generationMismatch,
      );
    });

    test('applies validation precedence for competing failures', () {
      final malformedAndBadChecksum = _mutateEnvelope((root) {
        root.remove('writtenAt');
        root['checksumSha256'] = '0' * 64;
      });
      _expectDeserializationRejected(
        malformedAndBadChecksum,
        DownloadSnapshotRejectionReason.malformedEnvelope,
      );

      final unsupportedAndMalformedFields = _mutateEnvelope((root) {
        root['schemaVersion'] = 2;
        root['checksumSha256'] = 'bad';
        root.remove('canonicalPayloadJson');
      });
      _expectDeserializationRejected(
        unsupportedAndMalformedFields,
        DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
      );

      final wrongChecksum = _minimalChecksum == '0' * 64 ? '1' * 64 : '0' * 64;
      final checksumAndInvalidPayload = _envelopeJsonForPayload(
        '{',
        checksumSha256: wrongChecksum,
      );
      _expectDeserializationRejected(
        checksumAndInvalidPayload,
        DownloadSnapshotRejectionReason.checksumMismatch,
      );

      final invalidPayloadAndGenerationMismatch = _envelopeJsonForPayload(
        '{"bad":true}',
        generation: 99,
      );
      _expectDeserializationRejected(
        invalidPayloadAndGenerationMismatch,
        DownloadSnapshotRejectionReason.invalidPayload,
      );

      final checksumAndGenerationMismatch = _envelopeJsonForPayload(
        DownloadSnapshotV1Codec.encode(_minimalSnapshot(generation: 1)),
        generation: 99,
        checksumSha256: wrongChecksum,
      );
      _expectDeserializationRejected(
        checksumAndGenerationMismatch,
        DownloadSnapshotRejectionReason.checksumMismatch,
      );
    });

    test('rejected results do not expose input or exception contents', () {
      const marker = 'SECRET_INPUT_MARKER';
      final result = DownloadSnapshotSerializer.deserialize(
        '{"$marker":"value"}',
      );
      expect(result, isA<DownloadSnapshotDeserializationRejected>());
      final rejected = result as DownloadSnapshotDeserializationRejected;
      expect(
        rejected.reason,
        DownloadSnapshotRejectionReason.malformedEnvelope,
      );
      expect(rejected.toString(), isNot(contains(marker)));
      expect(
        rejected.toString(),
        'DownloadSnapshotDeserializationRejected('
        'reason: DownloadSnapshotRejectionReason.malformedEnvelope)',
      );
    });
  });
}
