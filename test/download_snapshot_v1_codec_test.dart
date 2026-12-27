import 'dart:convert';

import 'package:downly/features/download_engine/data/persistence/models/download_capability_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_engine_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_record.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_store_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/canonical_json_writer.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_v1_codec.dart';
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
const _maxSafeIntegerText = '9007199254740991';

final _createdAt = DateTime.utc(2026, 1, 1, 12, 0, 0, 123, 456);
final _updatedAt = DateTime.utc(2026, 1, 2, 3, 4, 5, 654, 321);

const _rootKeys = <String>{'engineSnapshot', 'generation'};
const _engineSnapshotKeys = <String>{'queueState', 'records'};
const _queueStateKeys = <String>{
  'isPaused',
  'orderedTaskIds',
  'retryDeadlines',
  'revision',
  'updatedAt',
};
const _retryDeadlineKeys = <String>{'nextRetryAt', 'taskId'};
const _recordKeys = <String>{
  'capabilitySnapshot',
  'createdAt',
  'destination',
  'failure',
  'fileName',
  'id',
  'phase',
  'receivedBytes',
  'retryCount',
  'revision',
  'sourceUrlReference',
  'status',
  'title',
  'totalBytes',
  'updatedAt',
};
const _destinationKeys = <String>{'displayName', 'reference'};
const _failureKeys = <String>{
  'code',
  'httpStatusCode',
  'isRetryable',
  'message',
};
const _capabilitySnapshotKeys = <String>{
  'canPause',
  'canResume',
  'supportsRangeRequests',
};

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
  int generation = 42,
  required List<DownloadTaskRecord> records,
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
        status: DownloadStatus.failed,
        failure: DownloadFailure.permanent(
          code: 'invalid_url',
          message: 'Invalid source.',
        ),
        revision: 1,
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
      _record(
        id: 'task-5',
        status: DownloadStatus.paused,
        receivedBytes: '10',
        totalBytes: '100',
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
      _record(
        id: 'task-6',
        status: DownloadStatus.completed,
        receivedBytes: '100',
        totalBytes: '100',
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
      _record(
        id: 'task-7',
        status: DownloadStatus.cancelled,
        createdAt: _createdAt,
        updatedAt: _updatedAt,
      ),
      _record(
        id: 'task-8',
        status: DownloadStatus.failed,
        failure: DownloadFailure.network(),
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

String _emptyEncoded() {
  return DownloadSnapshotV1Codec.encode(
    _snapshot(
      generation: 0,
      records: const <DownloadTaskRecord>[],
      queueState: _queueState(updatedAt: DateTime.utc(2026, 1, 1)),
    ),
  );
}

Object? _toMutableJson(Object? value) {
  if (value is Map) {
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) {
        throw StateError('Test payload contains a non-string key.');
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

Map<String, Object?> _payloadRoot(String canonicalPayloadJson) {
  return _toMutableJson(jsonDecode(canonicalPayloadJson))
      as Map<String, Object?>;
}

String _mutate(
  String canonicalPayloadJson,
  void Function(Map<String, Object?> root) mutation,
) {
  final root = _payloadRoot(canonicalPayloadJson);
  mutation(root);
  return CanonicalJsonWriter.encode(root);
}

void _expectMutationFailure(
  String canonicalPayloadJson,
  void Function(Map<String, Object?> root) mutation,
) {
  final mutated = _mutate(canonicalPayloadJson, mutation);
  expect(
    () => DownloadSnapshotV1Codec.decode(mutated),
    throwsFormatException,
    reason: 'mutated payload must be rejected: $mutated',
  );
}

Map<String, Object?> _engine(Map<String, Object?> root) {
  return root['engineSnapshot']! as Map<String, Object?>;
}

Map<String, Object?> _queue(Map<String, Object?> root) {
  return _engine(root)['queueState']! as Map<String, Object?>;
}

List<Object?> _records(Map<String, Object?> root) {
  return _engine(root)['records']! as List<Object?>;
}

Map<String, Object?> _recordAt(Map<String, Object?> root, int index) {
  return _records(root)[index]! as Map<String, Object?>;
}

List<Object?> _deadlines(Map<String, Object?> root) {
  return _queue(root)['retryDeadlines']! as List<Object?>;
}

Map<String, Object?> _deadlineAt(Map<String, Object?> root, int index) {
  return _deadlines(root)[index]! as Map<String, Object?>;
}

Map<String, Object?> _destinationOf(Map<String, Object?> record) {
  return record['destination']! as Map<String, Object?>;
}

Map<String, Object?> _failureOf(Map<String, Object?> record) {
  return record['failure']! as Map<String, Object?>;
}

Map<String, Object?> _capabilityOf(Map<String, Object?> record) {
  return record['capabilitySnapshot']! as Map<String, Object?>;
}

void main() {
  group('DownloadSnapshotV1Codec encode', () {
    test('has schema version 1', () {
      expect(DownloadSnapshotV1Codec.schemaVersion, 1);
    });

    test('encodes an empty snapshot as canonical JSON', () {
      const expected =
          '{"engineSnapshot":{"queueState":{"isPaused":false,'
          '"orderedTaskIds":[],"retryDeadlines":[],"revision":0,'
          '"updatedAt":"2026-01-01T00:00:00.000000Z"},"records":[]},'
          '"generation":0}';

      final encoded = _emptyEncoded();
      expect(encoded, expected);
      expect(encoded.endsWith('\n'), isFalse);
      expect(encoded.codeUnitAt(0), isNot(0xFEFF));
      expect(
        DownloadSnapshotV1Codec.encode(
          _snapshot(
            generation: 0,
            records: const <DownloadTaskRecord>[],
            queueState: _queueState(updatedAt: DateTime.utc(2026, 1, 1)),
          ),
        ),
        encoded,
      );
    });

    test('emits all keys including explicit null nullable values', () {
      final encoded = DownloadSnapshotV1Codec.encode(_representativeSnapshot());
      final root = _payloadRoot(encoded);

      expect(root.keys.toList(), _rootKeys.toList()..sort());
      expect(_engine(root).keys.toList(), _engineSnapshotKeys.toList()..sort());
      expect(_queue(root).keys.toList(), _queueStateKeys.toList()..sort());
      expect(
        _deadlineAt(root, 0).keys.toList(),
        _retryDeadlineKeys.toList()..sort(),
      );

      final queued = _recordAt(root, 0);
      expect(queued.keys.toList(), _recordKeys.toList()..sort());
      expect(
        _destinationOf(queued).keys.toList(),
        _destinationKeys.toList()..sort(),
      );
      expect(
        _capabilityOf(queued).keys.toList(),
        _capabilitySnapshotKeys.toList()..sort(),
      );

      final failedHttp = _recordAt(root, 2);
      expect(
        _failureOf(failedHttp).keys.toList(),
        _failureKeys.toList()..sort(),
      );
      expect(_failureOf(failedHttp)['httpStatusCode'], 503);

      final failedPermanent = _recordAt(root, 3);
      expect(_failureOf(failedPermanent).containsKey('httpStatusCode'), isTrue);
      expect(_failureOf(failedPermanent)['httpStatusCode'], isNull);

      final downloading = _recordAt(root, 1);
      for (final nullableKey in [
        'capabilitySnapshot',
        'failure',
        'fileName',
        'title',
        'totalBytes',
      ]) {
        expect(downloading.containsKey(nullableKey), isTrue);
        expect(downloading[nullableKey], isNull);
      }
      expect(downloading.containsKey('phase'), isTrue);
      expect(downloading['phase'], 'transferring');
    });

    test('is deterministic and independent of map insertion order', () {
      final snapshot = _representativeSnapshot();
      final first = DownloadSnapshotV1Codec.encode(snapshot);
      final second = DownloadSnapshotV1Codec.encode(snapshot);

      expect(first, second);
      expect(CanonicalJsonWriter.encode(jsonDecode(first)), first);
      expect(first.contains('\n'), isFalse);
      expect(first.endsWith('\n'), isFalse);
    });

    test('preserves array order for records, queue IDs, and deadlines', () {
      final firstDeadline = DownloadRetryDeadline(
        taskId: 'task-2',
        nextRetryAt: DateTime.utc(2026, 2, 1),
      );
      final secondDeadline = DownloadRetryDeadline(
        taskId: 'stale-task',
        nextRetryAt: DateTime.utc(2025, 1, 1),
      );
      final snapshot = _snapshot(
        records: [
          _record(id: 'task-1'),
          _record(id: 'task-2'),
        ],
        queueState: _queueState(
          orderedTaskIds: ['task-2', 'task-1'],
          retryDeadlines: [secondDeadline, firstDeadline],
        ),
      );

      final decoded = DownloadSnapshotV1Codec.decode(
        DownloadSnapshotV1Codec.encode(snapshot),
      );
      expect(decoded.records.map((record) => record.id), ['task-1', 'task-2']);
      expect(decoded.queueState.orderedTaskIds, ['task-2', 'task-1']);
      expect(decoded.queueState.retryDeadlines, [
        secondDeadline,
        firstDeadline,
      ]);
    });

    test('never persists or encodes the source URL', () {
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

      final encoded = DownloadSnapshotV1Codec.encode(snapshot);
      expect(encoded, isNot(contains('https://')));
      expect(encoded, isNot(contains('cdn.example.com')));
      expect(encoded, isNot(contains('SECRET')));
      expect(encoded, contains(_reference));
      expect(encoded, contains('"sourceUrlReference"'));
      expect(encoded, isNot(contains('"sourceUrl"')));
      expect(encoded, isNot(contains('"sourceUri"')));

      final decoded = DownloadSnapshotV1Codec.decode(encoded);
      expect(decoded.records.single.sourceUrlReference, _reference);
      expect(decoded, snapshot);
    });

    test('supports numeric boundaries and maximum safe integers', () {
      final snapshot = _snapshot(
        generation: DownloadNumericLimits.maxSafeInteger,
        records: [
          _record(
            id: 'task-max',
            receivedBytes: _maxSafeIntegerText,
            totalBytes: _maxSafeIntegerText,
            retryCount: DownloadNumericLimits.maxSafeInteger,
            revision: DownloadNumericLimits.maxSafeInteger,
          ),
        ],
        queueState: _queueState(
          revision: DownloadNumericLimits.maxSafeInteger,
          orderedTaskIds: ['task-max'],
        ),
      );

      final encoded = DownloadSnapshotV1Codec.encode(snapshot);
      expect(encoded, contains('"generation":9007199254740991'));
      expect(DownloadSnapshotV1Codec.decode(encoded), snapshot);
    });

    test('rejects invalid title and fileName values on encode', () {
      final invalidTitles = ['', '   ', ' Clip', 'Clip ', '\tClip', 'Clip\n'];
      for (final title in invalidTitles) {
        final snapshot = _snapshot(
          records: [_record(title: title, status: DownloadStatus.paused)],
        );
        expect(
          () => DownloadSnapshotV1Codec.encode(snapshot),
          throwsArgumentError,
          reason: 'title "$title" must be rejected',
        );
      }

      final invalidFileNames = [
        '',
        '   ',
        ' clip.mp4',
        'clip.mp4 ',
        '.',
        '..',
        'dir/clip.mp4',
        r'dir\clip.mp4',
        'clip\u0000.mp4',
        'clip\n.mp4',
        'clip\u007f.mp4',
      ];
      for (final fileName in invalidFileNames) {
        final snapshot = _snapshot(
          records: [_record(fileName: fileName, status: DownloadStatus.paused)],
        );
        expect(
          () => DownloadSnapshotV1Codec.encode(snapshot),
          throwsArgumentError,
          reason: 'fileName "$fileName" must be rejected',
        );
      }
    });

    test('rejects timestamps outside the canonical year range on encode', () {
      final futureRecord = _record(
        status: DownloadStatus.paused,
        createdAt: DateTime.utc(10000),
        updatedAt: DateTime.utc(10000),
      );
      expect(
        () =>
            DownloadSnapshotV1Codec.encode(_snapshot(records: [futureRecord])),
        throwsArgumentError,
      );

      final negativeYearRecord = _record(
        status: DownloadStatus.paused,
        createdAt: DateTime.utc(-1),
        updatedAt: DateTime.utc(-1),
      );
      expect(
        () => DownloadSnapshotV1Codec.encode(
          _snapshot(records: [negativeYearRecord]),
        ),
        throwsArgumentError,
      );
    });

    test('round-trips non-ASCII strings directly', () {
      final snapshot = _snapshot(
        records: [
          _record(
            id: 'tâche-1',
            destination: DownloadDestination(
              reference: 'app://téléchargements',
              displayName: 'Téléchargements',
            ),
            title: 'Café 😀',
            fileName: 'vidéo.mp4',
            status: DownloadStatus.failed,
            failure: DownloadFailure.permanent(
              code: 'erreur',
              message: 'Échec de la source.',
            ),
          ),
        ],
      );

      final encoded = DownloadSnapshotV1Codec.encode(snapshot);
      expect(encoded, contains('Café 😀'));
      expect(encoded, contains('Téléchargements'));
      expect(DownloadSnapshotV1Codec.decode(encoded), snapshot);
    });

    test('does not mutate input snapshot collections', () {
      final snapshot = _representativeSnapshot();
      final recordIds = snapshot.records.map((record) => record.id).toList();
      final orderedIds = snapshot.queueState.orderedTaskIds.toList();
      final deadlines = snapshot.queueState.retryDeadlines.toList();

      DownloadSnapshotV1Codec.encode(snapshot);

      expect(snapshot.records.map((record) => record.id), recordIds);
      expect(snapshot.queueState.orderedTaskIds, orderedIds);
      expect(snapshot.queueState.retryDeadlines, deadlines);
    });
  });

  group('DownloadSnapshotV1Codec round trip and hydration', () {
    test('round-trips representative snapshots exactly', () {
      final snapshot = _representativeSnapshot();
      final encoded = DownloadSnapshotV1Codec.encode(snapshot);
      final decoded = DownloadSnapshotV1Codec.decode(encoded);

      expect(decoded, snapshot);
      expect(decoded.hashCode, snapshot.hashCode);
      expect(DownloadSnapshotV1Codec.encode(decoded), encoded);
    });

    test('round-trips every status and phase enum name', () {
      final records = <DownloadTaskRecord>[
        _record(id: 'queued'),
        for (final phase in DownloadPhase.values)
          _record(
            id: 'downloading-${phase.name}',
            status: DownloadStatus.downloading,
            phase: phase,
          ),
        _record(id: 'paused', status: DownloadStatus.paused),
        _record(id: 'completed', status: DownloadStatus.completed),
        _record(
          id: 'failed',
          status: DownloadStatus.failed,
          failure: DownloadFailure.network(),
        ),
        _record(id: 'cancelled', status: DownloadStatus.cancelled),
      ];
      final snapshot = _snapshot(
        records: records,
        queueState: _queueState(orderedTaskIds: ['queued']),
      );

      final encoded = DownloadSnapshotV1Codec.encode(snapshot);
      final decoded = DownloadSnapshotV1Codec.decode(encoded);
      expect(decoded, snapshot);
      expect(
        decoded.records.map((record) => record.status).toSet(),
        DownloadStatus.values.toSet(),
      );
      expect(
        decoded.records
            .where((record) => record.status == DownloadStatus.downloading)
            .map((record) => record.phase),
        DownloadPhase.values,
      );
    });

    test('preserves stale and past retry deadlines', () {
      final staleDeadline = DownloadRetryDeadline(
        taskId: 'deleted-task',
        nextRetryAt: DateTime.utc(2020, 1, 1),
      );
      final snapshot = _snapshot(
        records: [_record(id: 'task-1')],
        queueState: _queueState(
          orderedTaskIds: ['task-1'],
          retryDeadlines: [staleDeadline],
        ),
      );

      final decoded = DownloadSnapshotV1Codec.decode(
        DownloadSnapshotV1Codec.encode(snapshot),
      );
      expect(decoded.queueState.retryDeadlines, [staleDeadline]);
      expect(decoded.queueState.retryDeadlines.single.taskId, 'deleted-task');
    });

    test('hydrates tasks with null runtime capabilities', () {
      final snapshot = _representativeSnapshot();
      final decoded = DownloadSnapshotV1Codec.decode(
        DownloadSnapshotV1Codec.encode(snapshot),
      );
      final record = decoded.records.first;
      expect(record.capabilitySnapshot, isNotNull);

      final sourceUri = Uri.parse(
        'https://restored.example.com/files/clip.mp4?version=2',
      );
      final hydrated = record.hydrate(sourceUri: sourceUri);

      expect(hydrated.sourceUri, sourceUri);
      expect(hydrated.capabilities, isNull);
      expect(hydrated.request.title, 'Clip');
      expect(hydrated.request.fileName, 'clip.mp4');
      expect(hydrated.destination, record.destination);
      expect(hydrated.progress.receivedBytes, 123);
      expect(hydrated.progress.totalBytes, 456);
      expect(hydrated.retryCount, 2);
      expect(hydrated.revision, 5);
    });

    test('preserves diagnostic capability snapshots without authority', () {
      const snapshotCapability = DownloadCapabilitySnapshot(
        canPause: true,
        canResume: true,
        supportsRangeRequests: false,
      );
      final snapshot = _snapshot(
        records: [_record(capabilitySnapshot: snapshotCapability)],
        queueState: _queueState(orderedTaskIds: ['task-1']),
      );
      final decoded = DownloadSnapshotV1Codec.decode(
        DownloadSnapshotV1Codec.encode(snapshot),
      );

      expect(decoded.records.single.capabilitySnapshot, snapshotCapability);
      expect(
        decoded.records.single.capabilitySnapshot,
        isNot(same(snapshotCapability)),
      );
      expect(
        decoded.records.single
            .hydrate(sourceUri: Uri.parse('https://example.com/clip.mp4'))
            .capabilities,
        isNull,
      );
    });

    test('returns unmodifiable collections', () {
      final decoded = DownloadSnapshotV1Codec.decode(
        DownloadSnapshotV1Codec.encode(_representativeSnapshot()),
      );

      expect(
        () => decoded.records.add(_record(id: 'extra')),
        throwsUnsupportedError,
      );
      expect(
        () => decoded.queueState.orderedTaskIds.add('extra'),
        throwsUnsupportedError,
      );
      expect(
        () => decoded.queueState.retryDeadlines.add(
          DownloadRetryDeadline(
            taskId: 'extra',
            nextRetryAt: DateTime.utc(2026),
          ),
        ),
        throwsUnsupportedError,
      );
    });
  });

  group('DownloadSnapshotV1Codec strict canonical decoding', () {
    final encoded = DownloadSnapshotV1Codec.encode(_representativeSnapshot());
    final emptyEncoded = _emptyEncoded();

    test('rejects malformed JSON, trailing content, and non-object roots', () {
      final invalid = <String>[
        '',
        '{',
        'not json',
        '$emptyEncoded{}',
        '$emptyEncoded x',
        '[]',
        'null',
        'true',
        '1',
        '"text"',
        '\uFEFF$emptyEncoded',
      ];
      for (final input in invalid) {
        expect(
          () => DownloadSnapshotV1Codec.decode(input),
          throwsFormatException,
          reason: 'input "$input" must be rejected',
        );
      }
    });

    test('rejects whitespace and non-canonical key order', () {
      expect(
        () => DownloadSnapshotV1Codec.decode(' $emptyEncoded'),
        throwsFormatException,
      );
      expect(
        () => DownloadSnapshotV1Codec.decode('$emptyEncoded '),
        throwsFormatException,
      );
      expect(
        () => DownloadSnapshotV1Codec.decode('$emptyEncoded\n'),
        throwsFormatException,
      );
      expect(
        () => DownloadSnapshotV1Codec.decode(
          emptyEncoded.replaceFirst(':', ': '),
        ),
        throwsFormatException,
      );

      final root = _payloadRoot(emptyEncoded);
      final reversedRoot = <String, Object?>{
        'generation': root['generation'],
        'engineSnapshot': root['engineSnapshot'],
      };
      expect(
        () => DownloadSnapshotV1Codec.decode(jsonEncode(reversedRoot)),
        throwsFormatException,
      );

      final recordRoot = _payloadRoot(encoded);
      final record = _recordAt(recordRoot, 0);
      final reversedRecord = <String, Object?>{
        for (final key in record.keys.toList().reversed) key: record[key],
      };
      _records(recordRoot)[0] = reversedRecord;
      expect(
        () => DownloadSnapshotV1Codec.decode(jsonEncode(recordRoot)),
        throwsFormatException,
      );
    });

    test('rejects non-canonical escapes and duplicate keys', () {
      final escapedTitle = encoded.replaceFirst(
        '"title":"Clip"',
        r'"title":"\u0043lip"',
      );
      expect(escapedTitle, isNot(encoded));
      expect(
        () => DownloadSnapshotV1Codec.decode(escapedTitle),
        throwsFormatException,
      );

      final escapedKey = encoded.replaceFirst(
        '"id":"task-1"',
        r'"\u0069d":"task-1"',
      );
      expect(escapedKey, isNot(encoded));
      expect(
        () => DownloadSnapshotV1Codec.decode(escapedKey),
        throwsFormatException,
      );

      final duplicateRootKey = emptyEncoded.replaceFirst(
        '"generation":0',
        '"generation":0,"generation":0',
      );
      expect(duplicateRootKey, isNot(emptyEncoded));
      expect(
        () => DownloadSnapshotV1Codec.decode(duplicateRootKey),
        throwsFormatException,
      );

      final duplicateNestedKey = encoded.replaceFirst(
        '"isPaused":true',
        '"isPaused":true,"isPaused":true',
      );
      expect(duplicateNestedKey, isNot(encoded));
      expect(
        () => DownloadSnapshotV1Codec.decode(duplicateNestedKey),
        throwsFormatException,
      );
    });

    test('rejects non-canonical numbers and out-of-range integers', () {
      for (final replacement in [
        '1.0',
        '1e0',
        '-0',
        '-1',
        '9007199254740992',
      ]) {
        final input = emptyEncoded.replaceFirst(
          '"generation":0',
          '"generation":$replacement',
        );
        expect(
          () => DownloadSnapshotV1Codec.decode(input),
          throwsFormatException,
          reason: 'generation $replacement must be rejected',
        );
      }

      final outOfRangeRetryCount = encoded.replaceFirst(
        '"retryCount":2',
        '"retryCount":9007199254740992',
      );
      expect(outOfRangeRetryCount, isNot(encoded));
      expect(
        () => DownloadSnapshotV1Codec.decode(outOfRangeRetryCount),
        throwsFormatException,
      );

      final nonIntegerByteCount = encoded.replaceFirst(
        '"receivedBytes":"123"',
        '"receivedBytes":123',
      );
      expect(nonIntegerByteCount, isNot(encoded));
      expect(
        () => DownloadSnapshotV1Codec.decode(nonIntegerByteCount),
        throwsFormatException,
      );
    });

    test('rejects unpaired UTF-16 surrogate strings', () {
      final input = encoded.replaceFirst('"title":"Clip"', r'"title":"\ud800"');
      expect(input, isNot(encoded));
      expect(
        () => DownloadSnapshotV1Codec.decode(input),
        throwsFormatException,
      );
    });

    test('rejects missing and unknown keys at every object level', () {
      for (final key in _rootKeys) {
        _expectMutationFailure(encoded, (root) => root.remove(key));
      }
      _expectMutationFailure(encoded, (root) => root['schemaVersion'] = 1);
      _expectMutationFailure(
        encoded,
        (root) => root['sourceUrl'] = 'https://example.com/file.mp4',
      );

      for (final key in _engineSnapshotKeys) {
        _expectMutationFailure(encoded, (root) => _engine(root).remove(key));
      }
      _expectMutationFailure(encoded, (root) => _engine(root)['extra'] = true);

      for (final key in _queueStateKeys) {
        _expectMutationFailure(encoded, (root) => _queue(root).remove(key));
      }
      _expectMutationFailure(encoded, (root) => _queue(root)['extra'] = 1);

      for (final key in _retryDeadlineKeys) {
        _expectMutationFailure(
          encoded,
          (root) => _deadlineAt(root, 0).remove(key),
        );
      }
      _expectMutationFailure(
        encoded,
        (root) => _deadlineAt(root, 0)['extra'] = true,
      );

      for (final key in _recordKeys) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0).remove(key),
        );
      }
      _expectMutationFailure(
        encoded,
        (root) =>
            _recordAt(root, 0)['sourceUrl'] = 'https://example.com/file.mp4',
      );
      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 0)['headers'] = <String, Object?>{},
      );

      for (final key in _destinationKeys) {
        _expectMutationFailure(
          encoded,
          (root) => _destinationOf(_recordAt(root, 0)).remove(key),
        );
      }
      _expectMutationFailure(
        encoded,
        (root) => _destinationOf(_recordAt(root, 0))['extra'] = 'x',
      );

      for (final key in _failureKeys) {
        _expectMutationFailure(
          encoded,
          (root) => _failureOf(_recordAt(root, 2)).remove(key),
        );
      }
      _expectMutationFailure(
        encoded,
        (root) => _failureOf(_recordAt(root, 2))['extra'] = true,
      );

      for (final key in _capabilitySnapshotKeys) {
        _expectMutationFailure(
          encoded,
          (root) => _capabilityOf(_recordAt(root, 0)).remove(key),
        );
      }
      _expectMutationFailure(
        encoded,
        (root) => _capabilityOf(_recordAt(root, 0))['extra'] = false,
      );
    });

    test('rejects wrong JSON types for root, engine, and queue fields', () {
      for (final invalid in <Object?>[
        null,
        '42',
        true,
        <Object?>[],
        <String, Object?>{},
      ]) {
        _expectMutationFailure(encoded, (root) => root['generation'] = invalid);
        _expectMutationFailure(
          encoded,
          (root) => _engine(root)['queueState'] = invalid,
        );
        _expectMutationFailure(
          encoded,
          (root) => _queue(root)['revision'] = invalid,
        );
        _expectMutationFailure(
          encoded,
          (root) => _queue(root)['updatedAt'] = invalid,
        );
      }

      for (final invalid in <Object?>[
        null,
        '42',
        true,
        1,
        <String, Object?>{},
      ]) {
        _expectMutationFailure(
          encoded,
          (root) => _engine(root)['records'] = invalid,
        );
        _expectMutationFailure(
          encoded,
          (root) => _queue(root)['orderedTaskIds'] = invalid,
        );
        _expectMutationFailure(
          encoded,
          (root) => _queue(root)['retryDeadlines'] = invalid,
        );
      }

      for (final invalid in <Object?>[
        null,
        'true',
        1,
        <Object?>[],
        <String, Object?>{},
      ]) {
        _expectMutationFailure(
          encoded,
          (root) => _queue(root)['isPaused'] = invalid,
        );
      }

      _expectMutationFailure(encoded, (root) => _queue(root)['revision'] = -1);
      expect(
        () => DownloadSnapshotV1Codec.decode(
          encoded.replaceFirst('"revision":7', '"revision":9007199254740992'),
        ),
        throwsFormatException,
      );
    });

    test('rejects wrong JSON types and nulls for record fields', () {
      final invalidValues = <String, Object?>{
        'capabilitySnapshot': 'diagnostic',
        'createdAt': 123,
        'destination': <Object?>[],
        'failure': 'failed',
        'fileName': 1,
        'id': null,
        'phase': true,
        'receivedBytes': 123,
        'retryCount': '1',
        'revision': null,
        'sourceUrlReference': 12,
        'status': true,
        'title': <Object?>[],
        'totalBytes': false,
        'updatedAt': 456,
      };
      for (final entry in invalidValues.entries) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)[entry.key] = entry.value,
        );
      }

      final nonNullableRecordKeys = <String>[
        'createdAt',
        'destination',
        'id',
        'receivedBytes',
        'retryCount',
        'revision',
        'sourceUrlReference',
        'status',
        'updatedAt',
      ];
      for (final key in nonNullableRecordKeys) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)[key] = null,
        );
      }

      for (final key in _destinationKeys) {
        _expectMutationFailure(
          encoded,
          (root) => _destinationOf(_recordAt(root, 0))[key] = 1,
        );
        _expectMutationFailure(
          encoded,
          (root) => _destinationOf(_recordAt(root, 0))[key] = null,
        );
      }

      for (final key in ['canPause', 'canResume', 'supportsRangeRequests']) {
        _expectMutationFailure(
          encoded,
          (root) => _capabilityOf(_recordAt(root, 0))[key] = 1,
        );
        _expectMutationFailure(
          encoded,
          (root) => _capabilityOf(_recordAt(root, 0))[key] = null,
        );
      }

      for (final key in ['code', 'isRetryable', 'message']) {
        _expectMutationFailure(
          encoded,
          (root) => _failureOf(_recordAt(root, 2))[key] = null,
        );
      }
      _expectMutationFailure(
        encoded,
        (root) => _failureOf(_recordAt(root, 2))['isRetryable'] = 'true',
      );
      _expectMutationFailure(
        encoded,
        (root) => _failureOf(_recordAt(root, 2))['httpStatusCode'] = '503',
      );
    });

    test('rejects invalid enum names and lifecycle combinations', () {
      for (final invalidStatus in <Object?>[
        '',
        'Queued',
        'QUEUED',
        'unknown',
        null,
        1,
      ]) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)['status'] = invalidStatus,
        );
      }
      for (final invalidPhase in <Object?>[
        '',
        'Transferring',
        'TRANSFERRING',
        'unknown',
        1,
      ]) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 1)['phase'] = invalidPhase,
        );
      }

      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 0)['phase'] = 'preparing',
      );
      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 2)['failure'] = null,
      );
      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 0)['failure'] = _toMutableJson(
          _failureOf(_recordAt(root, 2)),
        ),
      );
    });

    test('rejects invalid failure retryability and HTTP statuses', () {
      for (final statusCode in <Object?>[99, 600, -1]) {
        _expectMutationFailure(
          encoded,
          (root) =>
              _failureOf(_recordAt(root, 2))['httpStatusCode'] = statusCode,
        );
      }
      _expectMutationFailure(
        encoded,
        (root) => _failureOf(_recordAt(root, 2))['isRetryable'] = false,
      );
      _expectMutationFailure(
        encoded,
        (root) => _failureOf(_recordAt(root, 2))['httpStatusCode'] = 200,
      );

      final nonRetryableHttp = _mutate(encoded, (root) {
        final failure = _failureOf(_recordAt(root, 2));
        failure['code'] = 'http_200';
        failure['message'] = 'OK response';
        failure['isRetryable'] = false;
        failure['httpStatusCode'] = 200;
      });
      final decoded = DownloadSnapshotV1Codec.decode(nonRetryableHttp);
      expect(decoded.records[2].failure!.httpStatusCode, 200);
      expect(decoded.records[2].failure!.isRetryable, isFalse);
    });

    test('rejects non-canonical byte counter strings and bounds', () {
      final invalidCounters = <Object?>[
        '',
        '00',
        '01',
        '-1',
        '+1',
        ' 1',
        '1 ',
        '1\n',
        '1.0',
        '1a',
        '9007199254740992',
        '999999999999999999999999999999',
      ];
      for (final counter in invalidCounters) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)['receivedBytes'] = counter,
        );
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)['totalBytes'] = counter,
        );
      }
      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 0)['receivedBytes'] = null,
      );

      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 0)['receivedBytes'] = '457',
      );
      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 0)['totalBytes'] = '122',
      );
    });

    test('rejects invalid source URL references', () {
      final invalidReferences = <Object?>[
        '',
        ''.padLeft(31, '0'),
        ''.padLeft(33, '0'),
        _reference.toUpperCase(),
        '${_reference.substring(1)}g',
        ' $_reference',
        '$_reference ',
        'https://example.com/file.mp4',
        null,
      ];
      for (final reference in invalidReferences) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)['sourceUrlReference'] = reference,
        );
      }
    });

    test('rejects non-trimmed persisted strings instead of normalizing', () {
      final mutations = <void Function(Map<String, Object?>)>[
        (root) => _recordAt(root, 0)['id'] = ' task-1 ',
        (root) => _recordAt(root, 0)['id'] = '   ',
        (root) => _recordAt(root, 0)['title'] = ' Clip ',
        (root) => _recordAt(root, 0)['title'] = '   ',
        (root) => _recordAt(root, 0)['title'] = '',
        (root) => _recordAt(root, 0)['fileName'] = ' clip.mp4 ',
        (root) => _recordAt(root, 0)['fileName'] = '   ',
        (root) => _destinationOf(_recordAt(root, 0))['reference'] =
            ' app://downloads ',
        (root) =>
            _destinationOf(_recordAt(root, 0))['displayName'] = ' Downloads ',
        (root) => _destinationOf(_recordAt(root, 0))['reference'] = '   ',
        (root) =>
            (_queue(root)['orderedTaskIds']! as List<Object?>)[0] = ' task-1 ',
        (root) => (_queue(root)['orderedTaskIds']! as List<Object?>)[0] = '   ',
        (root) => _deadlineAt(root, 0)['taskId'] = ' task-1 ',
        (root) => _deadlineAt(root, 0)['taskId'] = '',
        (root) => _failureOf(_recordAt(root, 2))['code'] = ' http_503 ',
        (root) => _failureOf(_recordAt(root, 2))['code'] = '   ',
        (root) =>
            _failureOf(_recordAt(root, 2))['message'] = ' Service unavailable ',
        (root) => _failureOf(_recordAt(root, 2))['message'] = '   ',
      ];
      for (final mutation in mutations) {
        _expectMutationFailure(encoded, mutation);
      }
    });

    test('rejects invalid fileName path and control characters', () {
      for (final fileName in [
        '.',
        '..',
        'dir/clip.mp4',
        r'dir\clip.mp4',
        'clip\u0000.mp4',
        'clip\n.mp4',
        'clip\u007f.mp4',
      ]) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)['fileName'] = fileName,
        );
      }
    });

    test('rejects every non-canonical UTC timestamp shape', () {
      final invalidTimestamps = <String>[
        '2026-01-01T12:00:00.123456+00:00',
        '2026-01-01T12:00:00.123456z',
        '2026-01-01T12:00:00.12345Z',
        '2026-01-01T12:00:00.1234567Z',
        '2026-01-01T12:00:00Z',
        '2026-01-01 12:00:00.123456Z',
        '2026-01-01T12:00:00.123456',
        '2026-01-01T24:00:00.000000Z',
        '2026-01-01T12:60:00.000000Z',
        '2026-01-01T12:00:60.000000Z',
        '2026-02-30T12:00:00.000000Z',
        '2025-02-29T12:00:00.000000Z',
        '0000-02-30T00:00:00.000000Z',
        '10000-01-01T00:00:00.000000Z',
        '',
      ];
      for (final timestamp in invalidTimestamps) {
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)['createdAt'] = timestamp,
        );
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)['updatedAt'] = timestamp,
        );
        _expectMutationFailure(
          encoded,
          (root) => _queue(root)['updatedAt'] = timestamp,
        );
      }

      _expectMutationFailure(
        encoded,
        (root) => _deadlineAt(root, 0)['nextRetryAt'] =
            '2026-01-01T12:00:00.000000+00:00',
      );
      _expectMutationFailure(
        encoded,
        (root) =>
            _recordAt(root, 0)['updatedAt'] = '2025-12-31T23:59:59.999999Z',
      );
      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 0)['createdAt'] = null,
      );
    });

    test('enforces duplicate and queue membership invariants', () {
      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 1)['id'] = 'task-1',
      );

      _expectMutationFailure(encoded, (root) {
        _queue(root)['orderedTaskIds'] = <Object?>[];
      });
      _expectMutationFailure(encoded, (root) {
        _queue(root)['orderedTaskIds'] = <Object?>['task-1', 'task-2'];
      });
      _expectMutationFailure(encoded, (root) {
        _queue(root)['orderedTaskIds'] = <Object?>['task-2'];
      });
      _expectMutationFailure(encoded, (root) {
        _queue(root)['orderedTaskIds'] = <Object?>['task-1', 'task-1'];
      });
      _expectMutationFailure(encoded, (root) {
        _queue(root)['orderedTaskIds'] = <Object?>['unknown-task'];
      });
      _expectMutationFailure(encoded, (root) {
        (_queue(root)['orderedTaskIds']! as List<Object?>)[0] = ' task-1 ';
      });
    });

    test('rejects duplicate retry deadline task IDs', () {
      _expectMutationFailure(encoded, (root) {
        _deadlineAt(root, 1)['taskId'] = 'task-1';
      });
    });

    test('rejects duplicate record IDs and invalid retry/revision bounds', () {
      _expectMutationFailure(
        encoded,
        (root) => _recordAt(root, 1)['id'] = 'task-1',
      );

      for (final key in ['retryCount', 'revision']) {
        _expectMutationFailure(encoded, (root) => _recordAt(root, 0)[key] = -1);
        _expectMutationFailure(
          encoded,
          (root) => _recordAt(root, 0)[key] = null,
        );
      }
    });
  });
}
