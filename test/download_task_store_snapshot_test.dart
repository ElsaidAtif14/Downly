import 'package:downly/features/download_engine/data/persistence/models/download_engine_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_record.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_store_snapshot.dart';
import 'package:downly/features/download_engine/domain/entities/download_queue_state.dart';
import 'package:downly/features/download_engine/domain/values/download_numeric_limits.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

const _validReference = '0123456789abcdef0123456789abcdef';
final _updatedAt = DateTime.utc(2026, 1, 1);

DownloadEngineSnapshot _engineSnapshot({bool isPaused = false}) {
  return DownloadEngineSnapshot(
    records: [
      DownloadTaskRecord.fromTask(
        testTask(id: 'task-1'),
        sourceUrlReference: _validReference,
      ),
    ],
    queueState: DownloadQueueState(
      isPaused: isPaused,
      orderedTaskIds: ['task-1'],
      updatedAt: _updatedAt,
    ),
  );
}

void main() {
  group('DownloadTaskStoreSnapshot', () {
    test('accepts generation zero and maxSafeInteger boundaries', () {
      expect(
        DownloadTaskStoreSnapshot(
          generation: 0,
          engineSnapshot: _engineSnapshot(),
        ).generation,
        0,
      );
      expect(
        DownloadTaskStoreSnapshot(
          generation: DownloadNumericLimits.maxSafeInteger,
          engineSnapshot: _engineSnapshot(),
        ).generation,
        DownloadNumericLimits.maxSafeInteger,
      );
    });

    test('rejects negative and overflowing generations', () {
      for (final generation in [-1, DownloadNumericLimits.maxSafeInteger + 1]) {
        expect(
          () => DownloadTaskStoreSnapshot(
            generation: generation,
            engineSnapshot: _engineSnapshot(),
          ),
          throwsRangeError,
          reason: 'generation $generation',
        );
      }
    });

    test('exposes convenience getters from the engine snapshot', () {
      final engineSnapshot = _engineSnapshot();
      final snapshot = DownloadTaskStoreSnapshot(
        generation: 5,
        engineSnapshot: engineSnapshot,
      );

      expect(snapshot.engineSnapshot, same(engineSnapshot));
      expect(snapshot.records, same(engineSnapshot.records));
      expect(snapshot.queueState, same(engineSnapshot.queueState));
    });

    test('implements equality and hashCode for generation and snapshot', () {
      final first = DownloadTaskStoreSnapshot(
        generation: 2,
        engineSnapshot: _engineSnapshot(),
      );
      final same = DownloadTaskStoreSnapshot(
        generation: 2,
        engineSnapshot: _engineSnapshot(),
      );
      final differentGeneration = DownloadTaskStoreSnapshot(
        generation: 3,
        engineSnapshot: _engineSnapshot(),
      );
      final differentEngineState = DownloadTaskStoreSnapshot(
        generation: 2,
        engineSnapshot: _engineSnapshot(isPaused: true),
      );

      expect(first, same);
      expect(first.hashCode, same.hashCode);
      expect(first, isNot(differentGeneration));
      expect(first, isNot(differentEngineState));
    });
  });
}
