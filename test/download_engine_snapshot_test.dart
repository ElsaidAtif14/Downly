import 'package:downly/features/download_engine/data/persistence/models/download_engine_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_record.dart';
import 'package:downly/features/download_engine/domain/entities/download_queue_state.dart';
import 'package:downly/features/download_engine/domain/entities/download_retry_deadline.dart';
import 'package:downly/features/download_engine/domain/enums/download_status.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

const _validReference = '0123456789abcdef0123456789abcdef';
final _queueUpdatedAt = DateTime.utc(2026, 1, 1, 12);

DownloadTaskRecord _record(
  String id, {
  DownloadStatus status = DownloadStatus.queued,
}) {
  return DownloadTaskRecord.fromTask(
    testTask(id: id, status: status),
    sourceUrlReference: _validReference,
  );
}

DownloadQueueState _queueState(
  List<String> orderedTaskIds, {
  List<DownloadRetryDeadline> retryDeadlines = const <DownloadRetryDeadline>[],
  bool isPaused = false,
}) {
  return DownloadQueueState(
    isPaused: isPaused,
    orderedTaskIds: orderedTaskIds,
    retryDeadlines: retryDeadlines,
    updatedAt: _queueUpdatedAt,
  );
}

void main() {
  group('DownloadEngineSnapshot', () {
    test('defensively copies records and exposes an unmodifiable list', () {
      final inputRecords = [_record('task-1'), _record('task-2')];
      final snapshot = DownloadEngineSnapshot(
        records: inputRecords,
        queueState: _queueState(['task-1', 'task-2']),
      );

      inputRecords.removeLast();
      inputRecords.add(_record('task-3'));

      expect(snapshot.records.map((record) => record.id), ['task-1', 'task-2']);
      expect(
        () => snapshot.records.add(_record('task-3')),
        throwsUnsupportedError,
      );
    });

    test('rejects duplicate task record IDs', () {
      expect(
        () => DownloadEngineSnapshot(
          records: [_record('task-1'), _record('task-1')],
          queueState: _queueState(['task-1']),
        ),
        throwsArgumentError,
      );
    });

    test('accepts an exact permutation of queued task IDs', () {
      final snapshot = DownloadEngineSnapshot(
        records: [
          _record('task-1'),
          _record('task-2'),
          _record('task-3', status: DownloadStatus.downloading),
          _record('task-4', status: DownloadStatus.paused),
        ],
        queueState: _queueState(['task-2', 'task-1']),
      );

      expect(snapshot.queueState.orderedTaskIds, ['task-2', 'task-1']);
    });

    test('rejects missing queued task IDs', () {
      expect(
        () => DownloadEngineSnapshot(
          records: [_record('task-1'), _record('task-2')],
          queueState: _queueState(['task-1']),
        ),
        throwsArgumentError,
      );
    });

    test('rejects extra and non-queued ordered task IDs', () {
      expect(
        () => DownloadEngineSnapshot(
          records: [_record('task-1'), _record('task-2')],
          queueState: _queueState(['task-1', 'task-2', 'task-3']),
        ),
        throwsArgumentError,
      );
      expect(
        () => DownloadEngineSnapshot(
          records: [
            _record('task-1'),
            _record('task-2', status: DownloadStatus.downloading),
          ],
          queueState: _queueState(['task-2']),
        ),
        throwsArgumentError,
      );
    });

    test('rejects duplicate ordered task IDs', () {
      expect(
        () => DownloadEngineSnapshot(
          records: [_record('task-1')],
          queueState: _queueState(['task-1', 'task-1']),
        ),
        throwsArgumentError,
      );
    });

    test('preserves stale retry deadlines for missing tasks', () {
      final staleDeadline = DownloadRetryDeadline(
        taskId: 'deleted-task',
        nextRetryAt: DateTime.utc(2026, 1, 1, 13),
      );
      final snapshot = DownloadEngineSnapshot(
        records: [_record('task-1')],
        queueState: _queueState(['task-1'], retryDeadlines: [staleDeadline]),
      );

      expect(snapshot.queueState.retryDeadlines, [staleDeadline]);
    });

    test('implements equality and hashCode for records and queue state', () {
      final first = DownloadEngineSnapshot(
        records: [_record('task-1'), _record('task-2')],
        queueState: _queueState(['task-1', 'task-2']),
      );
      final same = DownloadEngineSnapshot(
        records: [_record('task-1'), _record('task-2')],
        queueState: _queueState(['task-1', 'task-2']),
      );
      final swappedRecords = DownloadEngineSnapshot(
        records: [_record('task-2'), _record('task-1')],
        queueState: _queueState(['task-1', 'task-2']),
      );
      final pausedQueue = DownloadEngineSnapshot(
        records: [_record('task-1'), _record('task-2')],
        queueState: _queueState(['task-1', 'task-2'], isPaused: true),
      );

      expect(first, same);
      expect(first.hashCode, same.hashCode);
      expect(first, isNot(swappedRecords));
      expect(first, isNot(pausedQueue));
    });
  });
}
