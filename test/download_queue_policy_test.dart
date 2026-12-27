import 'package:downly/features/download_engine/domain/entities/download_task.dart';
import 'package:downly/features/download_engine/domain/enums/download_status.dart';
import 'package:downly/features/download_engine/domain/policies/download_queue_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

void main() {
  DownloadTask taskWith(
    String id,
    DownloadStatus status, {
    required DateTime createdAt,
  }) {
    if (status == DownloadStatus.failed) {
      return testFailedTask(id: id, createdAt: createdAt);
    }
    return testTask(id: id, status: status, createdAt: createdAt);
  }

  group('DownloadQueuePolicy', () {
    test(
      'defaults to two concurrent downloads and validates configuration',
      () {
        final policy = DownloadQueuePolicy();

        expect(policy.maxConcurrentDownloads, 2);
        expect(DownloadQueuePolicy.defaultMaxConcurrentDownloads, 2);
        expect(
          () => DownloadQueuePolicy(maxConcurrentDownloads: 0),
          throwsArgumentError,
        );
        expect(
          () => DownloadQueuePolicy(maxConcurrentDownloads: -1),
          throwsArgumentError,
        );
        expect(
          DownloadQueuePolicy(maxConcurrentDownloads: 3).maxConcurrentDownloads,
          3,
        );
      },
    );

    test('counts only downloading tasks as active', () {
      final policy = DownloadQueuePolicy();
      final base = DateTime.utc(2026, 1, 1);
      final tasks = [
        taskWith('queued', DownloadStatus.queued, createdAt: base),
        taskWith(
          'downloading',
          DownloadStatus.downloading,
          createdAt: base.add(const Duration(seconds: 1)),
        ),
        taskWith(
          'paused',
          DownloadStatus.paused,
          createdAt: base.add(const Duration(seconds: 2)),
        ),
        taskWith(
          'completed',
          DownloadStatus.completed,
          createdAt: base.add(const Duration(seconds: 3)),
        ),
        taskWith(
          'failed',
          DownloadStatus.failed,
          createdAt: base.add(const Duration(seconds: 4)),
        ),
        taskWith(
          'cancelled',
          DownloadStatus.cancelled,
          createdAt: base.add(const Duration(seconds: 5)),
        ),
      ];

      expect(policy.activeDownloadCount(tasks), 1);
      expect(policy.availableSlots(tasks), 1);
    });

    test('never reports negative available slots when over capacity', () {
      final policy = DownloadQueuePolicy(maxConcurrentDownloads: 1);
      final now = DateTime.utc(2026, 1, 1);
      final tasks = [
        taskWith('a', DownloadStatus.downloading, createdAt: now),
        taskWith(
          'b',
          DownloadStatus.downloading,
          createdAt: now.add(const Duration(seconds: 1)),
        ),
      ];

      expect(policy.activeDownloadCount(tasks), 2);
      expect(policy.availableSlots(tasks), 0);
      expect(policy.selectNextStarts(tasks), isEmpty);
    });

    test('orders deterministically by creation time and task id', () {
      final policy = DownloadQueuePolicy();
      final now = DateTime.utc(2026, 1, 1);
      final tasks = [
        taskWith('b', DownloadStatus.queued, createdAt: now),
        taskWith(
          'late',
          DownloadStatus.queued,
          createdAt: now.add(const Duration(seconds: 1)),
        ),
        taskWith('a', DownloadStatus.queued, createdAt: now),
      ];

      final ordered = policy.orderForExecution(tasks);

      expect(ordered.map((task) => task.id), ['a', 'b', 'late']);
      expect(tasks.map((task) => task.id), ['b', 'late', 'a']);
    });

    test('selects queued tasks up to available concurrency slots', () {
      final policy = DownloadQueuePolicy();
      final now = DateTime.utc(2026, 1, 1);
      final tasks = [
        taskWith('first', DownloadStatus.queued, createdAt: now),
        taskWith(
          'second',
          DownloadStatus.queued,
          createdAt: now.add(const Duration(seconds: 1)),
        ),
        taskWith(
          'third',
          DownloadStatus.queued,
          createdAt: now.add(const Duration(seconds: 2)),
        ),
      ];

      expect(policy.selectNextStarts(tasks).map((task) => task.id), [
        'first',
        'second',
      ]);

      final withActive = [
        ...tasks,
        taskWith(
          'active',
          DownloadStatus.downloading,
          createdAt: now.subtract(const Duration(seconds: 1)),
        ),
      ];
      expect(policy.selectNextStarts(withActive).map((task) => task.id), [
        'first',
      ]);

      final full = [
        ...withActive,
        taskWith(
          'active-2',
          DownloadStatus.downloading,
          createdAt: now.add(const Duration(seconds: 3)),
        ),
      ];
      expect(policy.selectNextStarts(full), isEmpty);
    });

    test('honors custom concurrency and ignores non-queued tasks', () {
      final policy = DownloadQueuePolicy(maxConcurrentDownloads: 3);
      final now = DateTime.utc(2026, 1, 1);
      final tasks = [
        taskWith('paused', DownloadStatus.paused, createdAt: now),
        taskWith(
          'queued-1',
          DownloadStatus.queued,
          createdAt: now.add(const Duration(seconds: 1)),
        ),
        taskWith(
          'paused-2',
          DownloadStatus.paused,
          createdAt: now.add(const Duration(seconds: 2)),
        ),
        taskWith(
          'queued-2',
          DownloadStatus.queued,
          createdAt: now.add(const Duration(seconds: 3)),
        ),
        taskWith(
          'queued-3',
          DownloadStatus.queued,
          createdAt: now.add(const Duration(seconds: 4)),
        ),
        taskWith(
          'queued-4',
          DownloadStatus.queued,
          createdAt: now.add(const Duration(seconds: 5)),
        ),
      ];

      final selected = policy.selectNextStarts(tasks);

      expect(selected.map((task) => task.id), [
        'queued-1',
        'queued-2',
        'queued-3',
      ]);
    });
  });
}
