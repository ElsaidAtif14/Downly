import 'package:downly/features/download_engine/domain/entities/download_queue_state.dart';
import 'package:downly/features/download_engine/domain/entities/download_retry_deadline.dart';
import 'package:downly/features/download_engine/domain/values/download_numeric_limits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadQueueState', () {
    test('supports default and explicit valid values', () {
      final updatedAt = DateTime.utc(2026, 1, 1, 12);
      final defaults = DownloadQueueState(updatedAt: updatedAt);

      expect(defaults.revision, 0);
      expect(defaults.isPaused, isFalse);
      expect(defaults.orderedTaskIds, isEmpty);
      expect(defaults.retryDeadlines, isEmpty);
      expect(defaults.updatedAt, updatedAt);

      final deadline = DownloadRetryDeadline(
        taskId: 'task-2',
        nextRetryAt: DateTime.utc(2026, 1, 1, 13),
      );
      final explicit = DownloadQueueState(
        revision: 4,
        isPaused: true,
        orderedTaskIds: [' task-2 ', 'task-1'],
        retryDeadlines: [deadline],
        updatedAt: updatedAt,
      );

      expect(explicit.revision, 4);
      expect(explicit.isPaused, isTrue);
      expect(explicit.orderedTaskIds, ['task-2', 'task-1']);
      expect(explicit.retryDeadlines, [deadline]);
      expect(explicit.updatedAt, updatedAt);
    });

    test('accepts revision boundaries and rejects invalid revisions', () {
      final updatedAt = DateTime.utc(2026, 1, 1);

      expect(DownloadQueueState(revision: 0, updatedAt: updatedAt).revision, 0);
      expect(
        DownloadQueueState(
          revision: DownloadNumericLimits.maxSafeInteger,
          updatedAt: updatedAt,
        ).revision,
        DownloadNumericLimits.maxSafeInteger,
      );

      for (final revision in [-1, DownloadNumericLimits.maxSafeInteger + 1]) {
        expect(
          () => DownloadQueueState(revision: revision, updatedAt: updatedAt),
          throwsRangeError,
          reason: 'revision $revision must be rejected',
        );
      }
    });

    test('accepts UTC updatedAt and rejects non-UTC values', () {
      final utc = DateTime.utc(2026, 1, 1);
      expect(DownloadQueueState(updatedAt: utc).updatedAt.isUtc, isTrue);
      expect(
        () => DownloadQueueState(updatedAt: DateTime(2026, 1, 1)),
        throwsArgumentError,
      );
    });

    test('rejects empty and whitespace-only ordered task IDs', () {
      final updatedAt = DateTime.utc(2026, 1, 1);

      for (final orderedTaskIds in [
        [''],
        ['task-1', '   '],
        ['\t\n'],
      ]) {
        expect(
          () => DownloadQueueState(
            orderedTaskIds: orderedTaskIds,
            updatedAt: updatedAt,
          ),
          throwsArgumentError,
          reason: '$orderedTaskIds must be rejected',
        );
      }
    });

    test('rejects duplicate ordered task IDs after trimming', () {
      expect(
        () => DownloadQueueState(
          orderedTaskIds: ['task-1', ' task-1 '],
          updatedAt: DateTime.utc(2026, 1, 1),
        ),
        throwsArgumentError,
      );
    });

    test('rejects duplicate retry deadline task IDs', () {
      expect(
        () => DownloadQueueState(
          retryDeadlines: [
            DownloadRetryDeadline(
              taskId: 'task-1',
              nextRetryAt: DateTime.utc(2026, 1, 1, 12),
            ),
            DownloadRetryDeadline(
              taskId: 'task-1',
              nextRetryAt: DateTime.utc(2026, 1, 1, 13),
            ),
          ],
          updatedAt: DateTime.utc(2026, 1, 1),
        ),
        throwsArgumentError,
      );
    });

    test('defensively copies input collections', () {
      final orderedTaskIds = <String>['task-1'];
      final retryDeadlines = <DownloadRetryDeadline>[
        DownloadRetryDeadline(
          taskId: 'task-1',
          nextRetryAt: DateTime.utc(2026, 1, 1, 12),
        ),
      ];
      final state = DownloadQueueState(
        orderedTaskIds: orderedTaskIds,
        retryDeadlines: retryDeadlines,
        updatedAt: DateTime.utc(2026, 1, 1),
      );

      orderedTaskIds[0] = 'changed';
      orderedTaskIds.add('task-2');
      retryDeadlines.add(
        DownloadRetryDeadline(
          taskId: 'task-2',
          nextRetryAt: DateTime.utc(2026, 1, 1, 13),
        ),
      );

      expect(state.orderedTaskIds, ['task-1']);
      expect(state.retryDeadlines.map((deadline) => deadline.taskId), [
        'task-1',
      ]);
    });

    test('exposes unmodifiable collections', () {
      final state = DownloadQueueState(
        orderedTaskIds: ['task-1'],
        retryDeadlines: [
          DownloadRetryDeadline(
            taskId: 'task-1',
            nextRetryAt: DateTime.utc(2026, 1, 1, 12),
          ),
        ],
        updatedAt: DateTime.utc(2026, 1, 1),
      );

      expect(() => state.orderedTaskIds.add('task-2'), throwsUnsupportedError);
      expect(
        () => state.retryDeadlines.add(
          DownloadRetryDeadline(
            taskId: 'task-2',
            nextRetryAt: DateTime.utc(2026, 1, 1, 13),
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test('preserves stale deadlines for tasks that are no longer present', () {
      final staleDeadline = DownloadRetryDeadline(
        taskId: 'deleted-task',
        nextRetryAt: DateTime.utc(2026, 1, 1, 12),
      );
      final state = DownloadQueueState(
        orderedTaskIds: ['task-1'],
        retryDeadlines: [staleDeadline],
        updatedAt: DateTime.utc(2026, 1, 1),
      );

      expect(state.retryDeadlines, [staleDeadline]);
    });

    test('implements equality and hashCode for all fields', () {
      final updatedAt = DateTime.utc(2026, 1, 1, 12);
      final deadline = DownloadRetryDeadline(
        taskId: 'task-1',
        nextRetryAt: DateTime.utc(2026, 1, 1, 13),
      );
      final first = DownloadQueueState(
        revision: 2,
        isPaused: true,
        orderedTaskIds: [' task-2 ', 'task-1'],
        retryDeadlines: [deadline],
        updatedAt: updatedAt,
      );
      final same = DownloadQueueState(
        revision: 2,
        isPaused: true,
        orderedTaskIds: ['task-2', 'task-1'],
        retryDeadlines: [
          DownloadRetryDeadline(
            taskId: 'task-1',
            nextRetryAt: DateTime.utc(2026, 1, 1, 13),
          ),
        ],
        updatedAt: DateTime.utc(2026, 1, 1, 12),
      );
      final differentOrder = DownloadQueueState(
        revision: 2,
        isPaused: true,
        orderedTaskIds: ['task-1', 'task-2'],
        retryDeadlines: [deadline],
        updatedAt: updatedAt,
      );

      expect(first, same);
      expect(first.hashCode, same.hashCode);
      expect(first, isNot(differentOrder));
      expect(
        first,
        isNot(
          DownloadQueueState(
            revision: 1,
            isPaused: true,
            orderedTaskIds: ['task-2', 'task-1'],
            retryDeadlines: [deadline],
            updatedAt: updatedAt,
          ),
        ),
      );
      expect(
        first,
        isNot(
          DownloadQueueState(
            revision: 2,
            isPaused: false,
            orderedTaskIds: ['task-2', 'task-1'],
            retryDeadlines: [deadline],
            updatedAt: updatedAt,
          ),
        ),
      );
      expect(
        first,
        isNot(
          DownloadQueueState(
            revision: 2,
            isPaused: true,
            orderedTaskIds: ['task-2', 'task-1'],
            retryDeadlines: const [],
            updatedAt: updatedAt,
          ),
        ),
      );
      expect(
        first,
        isNot(
          DownloadQueueState(
            revision: 2,
            isPaused: true,
            orderedTaskIds: ['task-2', 'task-1'],
            retryDeadlines: [deadline],
            updatedAt: DateTime.utc(2026, 1, 1, 12, 0, 1),
          ),
        ),
      );
    });
  });
}
