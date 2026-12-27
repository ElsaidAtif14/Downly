import 'package:downly/features/download_engine/domain/entities/download_retry_deadline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadRetryDeadline', () {
    test('trims and preserves a UTC deadline', () {
      final nextRetryAt = DateTime.utc(2026, 1, 2, 3, 4, 5, 6, 7);
      final deadline = DownloadRetryDeadline(
        taskId: '  task-1  ',
        nextRetryAt: nextRetryAt,
      );

      expect(deadline.taskId, 'task-1');
      expect(deadline.nextRetryAt, nextRetryAt);
      expect(deadline.nextRetryAt.isUtc, isTrue);
    });

    test('rejects empty and whitespace-only task IDs', () {
      for (final taskId in ['', '   ', '\t\n']) {
        expect(
          () => DownloadRetryDeadline(
            taskId: taskId,
            nextRetryAt: DateTime.utc(2026, 1, 1),
          ),
          throwsArgumentError,
          reason: 'taskId "$taskId" must be rejected',
        );
      }
    });

    test('rejects non-UTC deadlines', () {
      expect(
        () => DownloadRetryDeadline(
          taskId: 'task-1',
          nextRetryAt: DateTime(2026, 1, 1),
        ),
        throwsArgumentError,
      );
    });

    test('accepts deadlines already in the past', () {
      final past = DateTime.utc(2000, 1, 1);
      final deadline = DownloadRetryDeadline(
        taskId: 'task-1',
        nextRetryAt: past,
      );

      expect(deadline.nextRetryAt, past);
    });

    test('implements equality and hashCode by task ID and deadline', () {
      final nextRetryAt = DateTime.utc(2026, 1, 1, 12);
      final first = DownloadRetryDeadline(
        taskId: 'task-1',
        nextRetryAt: nextRetryAt,
      );
      final same = DownloadRetryDeadline(
        taskId: ' task-1 ',
        nextRetryAt: DateTime.utc(2026, 1, 1, 12),
      );
      final differentTask = DownloadRetryDeadline(
        taskId: 'task-2',
        nextRetryAt: nextRetryAt,
      );
      final differentTime = DownloadRetryDeadline(
        taskId: 'task-1',
        nextRetryAt: DateTime.utc(2026, 1, 1, 12, 0, 1),
      );

      expect(first, same);
      expect(first.hashCode, same.hashCode);
      expect(first, isNot(differentTask));
      expect(first, isNot(differentTime));
    });
  });
}
