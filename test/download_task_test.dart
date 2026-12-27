import 'package:downly/features/download_engine/domain/entities/download_capabilities.dart';
import 'package:downly/features/download_engine/domain/entities/download_failure.dart';
import 'package:downly/features/download_engine/domain/entities/download_progress.dart';
import 'package:downly/features/download_engine/domain/errors/download_revision_conflict_exception.dart';
import 'package:downly/features/download_engine/domain/errors/invalid_download_state_transition_exception.dart';
import 'package:downly/features/download_engine/domain/enums/download_phase.dart';
import 'package:downly/features/download_engine/domain/enums/download_status.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

void main() {
  group('DownloadTask', () {
    test('creates a safe queued task with no claimed capabilities', () {
      final task = testTask();

      expect(task.status, DownloadStatus.queued);
      expect(task.phase, isNull);
      expect(task.failure, isNull);
      expect(task.revision, 0);
      expect(task.progress, DownloadProgress.initial);
      expect(task.capabilities, DownloadCapabilities.none);
      expect(task.capabilities?.canPause, isFalse);
      expect(task.capabilities?.canResume, isFalse);
      expect(task.sourceUri, Uri.parse('https://example.com/files/video.mp4'));
      expect(task.destination.displayName, 'Downloads');
    });

    test(
      'supports explicitly unknown capabilities and preserves null copies',
      () {
        final unknown = testTask(capabilities: null);
        expect(unknown.capabilities, isNull);

        final copied = unknown.copyWith(
          progress: DownloadProgress(receivedBytes: 1, totalBytes: 2),
        );
        expect(copied.capabilities, isNull);

        final replaced = unknown.copyWith(capabilities: fullCapabilities);
        expect(replaced.capabilities, fullCapabilities);

        final cleared = replaced.copyWith(capabilities: null);
        expect(cleared.capabilities, isNull);
      },
    );

    test('preserves nullable capabilities through transitions', () {
      final unknownDownloading = testTask(
        status: DownloadStatus.downloading,
        capabilities: null,
      );
      expect(
        unknownDownloading.transitionTo(DownloadStatus.completed).capabilities,
        isNull,
      );

      final unknownQueued = testTask(capabilities: null);
      final downloading = unknownQueued.transitionTo(
        DownloadStatus.downloading,
      );
      expect(downloading.capabilities, isNull);

      final knownQueued = testTask(capabilities: fullCapabilities);
      final knownDownloading = knownQueued.transitionTo(
        DownloadStatus.downloading,
      );
      expect(knownDownloading.capabilities, fullCapabilities);

      final cleared = knownDownloading.transitionTo(
        DownloadStatus.completed,
        capabilities: null,
      );
      expect(cleared.capabilities, isNull);
    });

    test('handles null capabilities in equality and hashing', () {
      final first = testTask(capabilities: null);
      final second = testTask(capabilities: null);
      final knownNone = testTask(capabilities: DownloadCapabilities.none);

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first, isNot(knownNone));
      expect(first.toString(), contains('status: DownloadStatus.queued'));
    });

    test(
      'rejects invalid identifiers, counters, revisions, and timestamps',
      () {
        expect(() => testTask(id: '   '), throwsArgumentError);
        expect(() => testTask(retryCount: -1), throwsArgumentError);
        expect(() => testTask(revision: -1), throwsArgumentError);
        expect(
          () => testTask(
            createdAt: DateTime.utc(2026, 1, 2),
            updatedAt: DateTime.utc(2026, 1, 1),
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      'keeps execution phase separate from terminal and inactive statuses',
      () {
        for (final status in [
          DownloadStatus.queued,
          DownloadStatus.paused,
          DownloadStatus.completed,
          DownloadStatus.cancelled,
        ]) {
          expect(
            () => testTask(status: status, phase: DownloadPhase.transferring),
            throwsArgumentError,
            reason: '$status must not carry a phase',
          );
        }

        expect(
          () => testTask(
            status: DownloadStatus.failed,
            phase: DownloadPhase.transferring,
            failure: DownloadFailure.http(500),
          ),
          throwsArgumentError,
        );

        final downloading = testTask(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
        );
        expect(downloading.phase, DownloadPhase.transferring);
        expect(testTask(status: DownloadStatus.downloading).phase, isNull);
      },
    );

    test('requires a failure only for failed tasks', () {
      expect(
        () => testTask(status: DownloadStatus.failed),
        throwsArgumentError,
      );
      expect(
        () => testTask(
          status: DownloadStatus.completed,
          failure: DownloadFailure.http(500),
        ),
        throwsArgumentError,
      );

      final failure = DownloadFailure.http(503);
      final failed = testFailedTask(failure: failure);
      expect(failed.status, DownloadStatus.failed);
      expect(failed.failure, failure);
    });

    test(
      'copyWith updates only non-lifecycle fields and increments revision',
      () {
        final original = testTask();
        final updated = original.copyWith(
          expectedRevision: 0,
          progress: DownloadProgress(receivedBytes: 10, totalBytes: 100),
          capabilities: fullCapabilities,
          updatedAt: DateTime.utc(2026, 1, 1, 0, 1),
        );

        expect(original.revision, 0);
        expect(original.status, DownloadStatus.queued);
        expect(updated.status, DownloadStatus.queued);
        expect(updated.phase, isNull);
        expect(updated.revision, 1);
        expect(updated.capabilities, fullCapabilities);
        expect(updated.progress.receivedBytes, 10);
        expect(updated.updatedAt, DateTime.utc(2026, 1, 1, 0, 1));

        final completed = testTask(status: DownloadStatus.completed);
        final updatedCompleted = completed.copyWith(
          progress: DownloadProgress(receivedBytes: 5, totalBytes: 10),
        );
        expect(updatedCompleted.status, DownloadStatus.completed);
        expect(updatedCompleted.revision, 1);
      },
    );

    test(
      'transitionTo moves queued task to downloading with validated details',
      () {
        final original = testTask();
        final updated = original.transitionTo(
          DownloadStatus.downloading,
          expectedRevision: 0,
          phase: DownloadPhase.preparing,
          progress: DownloadProgress(receivedBytes: 10, totalBytes: 100),
          capabilities: fullCapabilities,
          updatedAt: DateTime.utc(2026, 1, 1, 0, 1),
        );

        expect(original.status, DownloadStatus.queued);
        expect(original.revision, 0);
        expect(original.phase, isNull);
        expect(updated.status, DownloadStatus.downloading);
        expect(updated.phase, DownloadPhase.preparing);
        expect(updated.revision, 1);
        expect(updated.capabilities, fullCapabilities);
        expect(updated.progress.receivedBytes, 10);
        expect(updated.updatedAt, DateTime.utc(2026, 1, 1, 0, 1));
      },
    );

    test('rejects stale revision updates with a typed conflict', () {
      final task = testTask(revision: 2);

      expect(
        () => task.copyWith(
          expectedRevision: 1,
          progress: DownloadProgress(receivedBytes: 1, totalBytes: 2),
        ),
        throwsA(
          isA<DownloadRevisionConflictException>()
              .having((error) => error.taskId, 'taskId', 'task-1')
              .having((error) => error.expectedRevision, 'expectedRevision', 1)
              .having((error) => error.actualRevision, 'actualRevision', 2),
        ),
      );
      expect(
        () =>
            task.transitionTo(DownloadStatus.downloading, expectedRevision: 1),
        throwsA(isA<DownloadRevisionConflictException>()),
      );
      expect(
        () =>
            testFailedTask(revision: 2)
                .retry(maxRetries: 3, expectedRevision: 1),
        throwsA(isA<DownloadRevisionConflictException>()),
      );
    });

    test('clears transient phase and failure when leaving their statuses', () {
      final downloading = testTask(
        status: DownloadStatus.downloading,
        phase: DownloadPhase.transferring,
        capabilities: fullCapabilities,
      );

      final paused = downloading.transitionTo(DownloadStatus.paused);
      expect(paused.status, DownloadStatus.paused);
      expect(paused.phase, isNull);
      expect(paused.revision, 1);

      final failed = downloading.transitionTo(
        DownloadStatus.failed,
        failure: DownloadFailure.http(503),
      );
      expect(failed.status, DownloadStatus.failed);
      expect(failed.phase, isNull);
      expect(failed.failure, DownloadFailure.http(503));

      final cancelled = failed.transitionTo(DownloadStatus.cancelled);
      expect(cancelled.status, DownloadStatus.cancelled);
      expect(cancelled.failure, isNull);

      final failedTask = testFailedTask();
      final retried = failedTask.retry(maxRetries: 3);
      expect(retried.status, DownloadStatus.queued);
      expect(retried.failure, isNull);
      expect(retried.retryCount, 1);
      expect(retried.revision, 1);
    });

    test('validates transition arguments for phase and failure', () {
      final task = testTask();
      final downloading = testTask(status: DownloadStatus.downloading);

      expect(
        () => task.transitionTo(
          DownloadStatus.downloading,
          failure: DownloadFailure.http(503),
        ),
        throwsArgumentError,
      );
      expect(
        () => task.transitionTo(
          DownloadStatus.paused,
          phase: DownloadPhase.preparing,
        ),
        throwsArgumentError,
      );
      expect(
        () => task.transitionTo(
          DownloadStatus.queued,
          phase: DownloadPhase.preparing,
        ),
        throwsArgumentError,
      );
      expect(
        () => downloading.transitionTo(DownloadStatus.failed),
        throwsArgumentError,
      );
    });

    test('rejects contradictory set and clear flags in copyWith', () {
      final task = testTask();

      expect(
        () => task.copyWith(phase: DownloadPhase.preparing, clearPhase: true),
        throwsArgumentError,
      );
    });

    test('prevents illegal lifecycle transitions through transitionTo', () {
      final cases = [
        (testTask(status: DownloadStatus.completed), DownloadStatus.queued),
        (
          testTask(status: DownloadStatus.cancelled),
          DownloadStatus.downloading,
        ),
        (testFailedTask(), DownloadStatus.queued),
        (testTask(), DownloadStatus.completed),
        (testTask(status: DownloadStatus.downloading), DownloadStatus.queued),
        (
          testTask(
            status: DownloadStatus.paused,
            capabilities: fullCapabilities,
          ),
          DownloadStatus.completed,
        ),
      ];

      for (final (task, target) in cases) {
        expect(
          () => task.transitionTo(target),
          throwsA(
            isA<InvalidDownloadStateTransitionException>()
                .having((error) => error.from, 'from', task.status)
                .having((error) => error.to, 'to', target)
                .having((error) => error.isRetry, 'isRetry', isFalse),
          ),
          reason: '${task.status} -> $target',
        );
      }
    });

    test('completed and cancelled tasks are terminal', () {
      for (final status in [
        DownloadStatus.completed,
        DownloadStatus.cancelled,
      ]) {
        final task = testTask(status: status);
        for (final target in DownloadStatus.values) {
          final failure = target == DownloadStatus.failed
              ? DownloadFailure.http(503)
              : null;
          expect(
            () => task.transitionTo(target, failure: failure),
            throwsA(isA<InvalidDownloadStateTransitionException>()),
            reason: '$status -> $target',
          );
        }
      }
    });

    test(
      'pausing requires capability, and leaving downloading clears phase',
      () {
        final downloading = testTask(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.preparing,
        );

        expect(
          () => downloading.transitionTo(DownloadStatus.paused),
          throwsA(isA<InvalidDownloadStateTransitionException>()),
        );
        expect(
          () => testTask().transitionTo(DownloadStatus.paused),
          throwsA(isA<InvalidDownloadStateTransitionException>()),
        );

        final pausable = downloading.copyWith(
          capabilities: const DownloadCapabilities(canPause: true),
        );
        final paused = pausable.transitionTo(DownloadStatus.paused);
        expect(paused.status, DownloadStatus.paused);
        expect(paused.phase, isNull);
      },
    );

    test('resuming a paused task requires canResume capability', () {
      final paused = testTask(status: DownloadStatus.paused);
      final pauseOnly = testTask(
        status: DownloadStatus.paused,
        capabilities: const DownloadCapabilities(canPause: true),
      );

      for (final target in [
        DownloadStatus.queued,
        DownloadStatus.downloading,
      ]) {
        expect(
          () => paused.transitionTo(target),
          throwsA(isA<InvalidDownloadStateTransitionException>()),
          reason: 'paused -> $target without capabilities',
        );
        expect(
          () => pauseOnly.transitionTo(target),
          throwsA(isA<InvalidDownloadStateTransitionException>()),
          reason: 'paused -> $target with pause only',
        );
      }

      final resumable = testTask(
        status: DownloadStatus.paused,
        capabilities: const DownloadCapabilities(canResume: true),
      );
      expect(
        resumable.transitionTo(DownloadStatus.queued).status,
        DownloadStatus.queued,
      );
      expect(
        resumable.transitionTo(DownloadStatus.downloading).status,
        DownloadStatus.downloading,
      );
    });

    test('failed to queued requires explicit eligible retry', () {
      final retryable = testFailedTask();
      expect(
        () => retryable.transitionTo(DownloadStatus.queued),
        throwsA(
          isA<InvalidDownloadStateTransitionException>().having(
            (error) => error.isRetry,
            'isRetry',
            isFalse,
          ),
        ),
      );
      expect(retryable.retry(maxRetries: 3).status, DownloadStatus.queued);
      expect(retryable.retry(maxRetries: 3).retryCount, 1);

      for (final task in [
        testTask(),
        testTask(status: DownloadStatus.downloading),
        testTask(status: DownloadStatus.completed),
        testTask(status: DownloadStatus.cancelled),
      ]) {
        expect(
          () => task.retry(maxRetries: 3),
          throwsA(
            isA<InvalidDownloadStateTransitionException>().having(
              (error) => error.isRetry,
              'isRetry',
              isTrue,
            ),
          ),
          reason: task.status.name,
        );
      }
    });

    test('denies pause and resume when runtime capabilities are unknown', () {
      for (final task in [
        testTask(capabilities: null),
        testTask(status: DownloadStatus.downloading, capabilities: null),
      ]) {
        expect(
          () => task.transitionTo(DownloadStatus.paused),
          throwsA(isA<InvalidDownloadStateTransitionException>()),
          reason: '${task.status} -> paused with unknown capabilities',
        );
      }

      final paused = testTask(
        status: DownloadStatus.paused,
        capabilities: null,
      );
      for (final target in [
        DownloadStatus.queued,
        DownloadStatus.downloading,
      ]) {
        expect(
          () => paused.transitionTo(target),
          throwsA(isA<InvalidDownloadStateTransitionException>()),
          reason: 'paused -> $target with unknown capabilities',
        );
      }
    });

    test(
      'keeps unconditional transitions available with unknown capabilities',
      () {
        expect(
          testTask(capabilities: null)
              .transitionTo(DownloadStatus.downloading)
              .status,
          DownloadStatus.downloading,
        );
        expect(
          testTask(capabilities: null)
              .transitionTo(DownloadStatus.cancelled)
              .status,
          DownloadStatus.cancelled,
        );
        expect(
          testTask(
            status: DownloadStatus.downloading,
            capabilities: null,
          ).transitionTo(DownloadStatus.completed).status,
          DownloadStatus.completed,
        );
        expect(
          testTask(
            status: DownloadStatus.paused,
            capabilities: null,
          ).transitionTo(DownloadStatus.cancelled).status,
          DownloadStatus.cancelled,
        );
        expect(
          testFailedTask(capabilities: null)
              .transitionTo(DownloadStatus.cancelled)
              .status,
          DownloadStatus.cancelled,
        );
        expect(
          testFailedTask(capabilities: null).retry(maxRetries: 3).status,
          DownloadStatus.queued,
        );
      },
    );

    test('retry rejects permanent failures and exhausted retry limits', () {
      for (final failure in [
        DownloadFailure.http(404),
        DownloadFailure.permanent(
          code: 'destination_denied',
          message: 'Storage permission was denied.',
        ),
      ]) {
        final failed = testFailedTask(failure: failure);
        expect(
          () => failed.retry(maxRetries: 3),
          throwsA(
            isA<InvalidDownloadStateTransitionException>()
                .having((error) => error.isRetry, 'isRetry', isTrue)
                .having((error) => error.from, 'from', DownloadStatus.failed)
                .having((error) => error.to, 'to', DownloadStatus.queued),
          ),
        );
      }

      expect(
        () => testFailedTask(retryCount: 3).retry(maxRetries: 3),
        throwsA(isA<InvalidDownloadStateTransitionException>()),
      );
      expect(
        testFailedTask(
          retryCount: 2,
          failure: DownloadFailure.network(),
        ).retry(maxRetries: 3).retryCount,
        3,
      );
      expect(() => testFailedTask().retry(maxRetries: -1), throwsArgumentError);
    });

    test('does not treat 100 percent progress as completion', () {
      final downloading = testTask(
        status: DownloadStatus.downloading,
        phase: DownloadPhase.finalizing,
        progress: DownloadProgress(receivedBytes: 100, totalBytes: 100),
      );

      expect(downloading.progress.fraction, 1);
      expect(downloading.status, DownloadStatus.downloading);
      expect(downloading.phase, DownloadPhase.finalizing);

      final completed = downloading.transitionTo(DownloadStatus.completed);
      expect(completed.status, DownloadStatus.completed);
      expect(completed.phase, isNull);

      final unknownTotalCompleted = testTask(
        status: DownloadStatus.completed,
        progress: DownloadProgress(receivedBytes: 10),
      );
      expect(unknownTotalCompleted.progress.fraction, isNull);
      expect(unknownTotalCompleted.status, DownloadStatus.completed);
    });
  });
}
