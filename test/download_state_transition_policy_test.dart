import 'package:downly/features/download_engine/domain/entities/download_capabilities.dart';
import 'package:downly/features/download_engine/domain/errors/invalid_download_state_transition_exception.dart';
import 'package:downly/features/download_engine/domain/enums/download_status.dart';
import 'package:downly/features/download_engine/domain/policies/download_state_transition_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

void main() {
  group('DownloadStateTransitionPolicy', () {
    test('allows the normal lifecycle transitions with full capabilities', () {
      const validTransitions = {
        (DownloadStatus.queued, DownloadStatus.downloading),
        (DownloadStatus.queued, DownloadStatus.paused),
        (DownloadStatus.queued, DownloadStatus.cancelled),
        (DownloadStatus.downloading, DownloadStatus.paused),
        (DownloadStatus.downloading, DownloadStatus.completed),
        (DownloadStatus.downloading, DownloadStatus.failed),
        (DownloadStatus.downloading, DownloadStatus.cancelled),
        (DownloadStatus.paused, DownloadStatus.queued),
        (DownloadStatus.paused, DownloadStatus.downloading),
        (DownloadStatus.paused, DownloadStatus.cancelled),
        (DownloadStatus.failed, DownloadStatus.cancelled),
      };

      for (final transition in validTransitions) {
        expect(
          DownloadStateTransitionPolicy.canTransition(
            from: transition.$1,
            to: transition.$2,
            capabilities: fullCapabilities,
          ),
          isTrue,
          reason: '${transition.$1} -> ${transition.$2}',
        );
      }
    });

    test('rejects invalid transitions, including same-state transitions', () {
      const invalidTransitions = {
        (DownloadStatus.queued, DownloadStatus.queued),
        (DownloadStatus.queued, DownloadStatus.completed),
        (DownloadStatus.queued, DownloadStatus.failed),
        (DownloadStatus.downloading, DownloadStatus.queued),
        (DownloadStatus.downloading, DownloadStatus.downloading),
        (DownloadStatus.paused, DownloadStatus.completed),
        (DownloadStatus.paused, DownloadStatus.failed),
        (DownloadStatus.failed, DownloadStatus.downloading),
        (DownloadStatus.failed, DownloadStatus.queued),
      };

      for (final transition in invalidTransitions) {
        expect(
          DownloadStateTransitionPolicy.canTransition(
            from: transition.$1,
            to: transition.$2,
            capabilities: fullCapabilities,
          ),
          isFalse,
          reason: '${transition.$1} -> ${transition.$2}',
        );
      }
    });

    test('completed and cancelled tasks are terminal', () {
      for (final status in [
        DownloadStatus.completed,
        DownloadStatus.cancelled,
      ]) {
        for (final target in DownloadStatus.values) {
          expect(
            DownloadStateTransitionPolicy.canTransition(
              from: status,
              to: target,
              capabilities: fullCapabilities,
            ),
            isFalse,
            reason: '$status -> $target',
          );
          expect(
            DownloadStateTransitionPolicy.canRetry(from: status, to: target),
            isFalse,
            reason: '$status -> $target',
          );
        }
      }
    });

    test('only an explicit retry returns a failed task to queued', () {
      expect(
        DownloadStateTransitionPolicy.canRetry(
          from: DownloadStatus.failed,
          to: DownloadStatus.queued,
        ),
        isTrue,
      );
      expect(
        DownloadStateTransitionPolicy.canRetry(
          from: DownloadStatus.failed,
          to: DownloadStatus.downloading,
        ),
        isFalse,
      );
      expect(
        DownloadStateTransitionPolicy.canRetry(
          from: DownloadStatus.downloading,
          to: DownloadStatus.queued,
        ),
        isFalse,
      );
      expect(
        DownloadStateTransitionPolicy.canTransition(
          from: DownloadStatus.failed,
          to: DownloadStatus.queued,
          capabilities: fullCapabilities,
        ),
        isFalse,
      );
      expect(
        () => DownloadStateTransitionPolicy.ensureRetry(
          from: DownloadStatus.failed,
          to: DownloadStatus.queued,
        ),
        returnsNormally,
      );
      expect(
        () => DownloadStateTransitionPolicy.ensureRetry(
          from: DownloadStatus.failed,
          to: DownloadStatus.downloading,
        ),
        throwsA(
          isA<InvalidDownloadStateTransitionException>()
              .having((error) => error.isRetry, 'isRetry', isTrue)
              .having((error) => error.from, 'from', DownloadStatus.failed)
              .having((error) => error.to, 'to', DownloadStatus.downloading),
        ),
      );
    });

    test('pausing requires executor canPause support', () {
      const noPause = DownloadCapabilities(canResume: true);

      expect(
        DownloadStateTransitionPolicy.canTransition(
          from: DownloadStatus.downloading,
          to: DownloadStatus.paused,
          capabilities: DownloadCapabilities.none,
        ),
        isFalse,
      );
      expect(
        DownloadStateTransitionPolicy.canTransition(
          from: DownloadStatus.queued,
          to: DownloadStatus.paused,
          capabilities: noPause,
        ),
        isFalse,
      );
      expect(
        DownloadStateTransitionPolicy.canTransition(
          from: DownloadStatus.downloading,
          to: DownloadStatus.paused,
          capabilities: const DownloadCapabilities(canPause: true),
        ),
        isTrue,
      );
      expect(
        DownloadStateTransitionPolicy.canTransition(
          from: DownloadStatus.queued,
          to: DownloadStatus.paused,
          capabilities: const DownloadCapabilities(canPause: true),
        ),
        isTrue,
      );
    });

    test('resuming a paused task requires executor canResume support', () {
      const pauseOnly = DownloadCapabilities(canPause: true);
      const resumeOnly = DownloadCapabilities(canResume: true);

      for (final target in [
        DownloadStatus.queued,
        DownloadStatus.downloading,
      ]) {
        expect(
          DownloadStateTransitionPolicy.canTransition(
            from: DownloadStatus.paused,
            to: target,
            capabilities: DownloadCapabilities.none,
          ),
          isFalse,
          reason: 'paused -> $target without capabilities',
        );
        expect(
          DownloadStateTransitionPolicy.canTransition(
            from: DownloadStatus.paused,
            to: target,
            capabilities: pauseOnly,
          ),
          isFalse,
          reason: 'paused -> $target with pause only',
        );
        expect(
          DownloadStateTransitionPolicy.canTransition(
            from: DownloadStatus.paused,
            to: target,
            capabilities: resumeOnly,
          ),
          isTrue,
          reason: 'paused -> $target with resume capability',
        );
      }
    });

    test('unknown capabilities deny optional pause and resume', () {
      expect(
        DownloadStateTransitionPolicy.canTransition(
          from: DownloadStatus.queued,
          to: DownloadStatus.paused,
          capabilities: null,
        ),
        isFalse,
      );
      expect(
        DownloadStateTransitionPolicy.canTransition(
          from: DownloadStatus.downloading,
          to: DownloadStatus.paused,
          capabilities: null,
        ),
        isFalse,
      );
      for (final target in [
        DownloadStatus.queued,
        DownloadStatus.downloading,
      ]) {
        expect(
          DownloadStateTransitionPolicy.canTransition(
            from: DownloadStatus.paused,
            to: target,
            capabilities: null,
          ),
          isFalse,
          reason: 'paused -> $target with unknown capabilities',
        );
      }
      expect(
        () => DownloadStateTransitionPolicy.ensureTransition(
          from: DownloadStatus.queued,
          to: DownloadStatus.paused,
          capabilities: null,
        ),
        throwsA(isA<InvalidDownloadStateTransitionException>()),
      );
    });

    test(
      'unknown capabilities preserve unconditional transitions and retry',
      () {
        const unconditionalTransitions = [
          (DownloadStatus.queued, DownloadStatus.downloading),
          (DownloadStatus.queued, DownloadStatus.cancelled),
          (DownloadStatus.downloading, DownloadStatus.completed),
          (DownloadStatus.downloading, DownloadStatus.failed),
          (DownloadStatus.downloading, DownloadStatus.cancelled),
          (DownloadStatus.paused, DownloadStatus.cancelled),
          (DownloadStatus.failed, DownloadStatus.cancelled),
        ];

        for (final transition in unconditionalTransitions) {
          expect(
            DownloadStateTransitionPolicy.canTransition(
              from: transition.$1,
              to: transition.$2,
              capabilities: null,
            ),
            isTrue,
            reason: '${transition.$1} -> ${transition.$2}',
          );
        }
        expect(
          () => DownloadStateTransitionPolicy.ensureTransition(
            from: DownloadStatus.downloading,
            to: DownloadStatus.completed,
            capabilities: null,
          ),
          returnsNormally,
        );
        expect(
          DownloadStateTransitionPolicy.canRetry(
            from: DownloadStatus.failed,
            to: DownloadStatus.queued,
          ),
          isTrue,
        );
        expect(
          () => DownloadStateTransitionPolicy.ensureRetry(
            from: DownloadStatus.failed,
            to: DownloadStatus.queued,
          ),
          returnsNormally,
        );
      },
    );

    test('cancellation stays available without optional capabilities', () {
      for (final from in [
        DownloadStatus.queued,
        DownloadStatus.downloading,
        DownloadStatus.paused,
        DownloadStatus.failed,
      ]) {
        expect(
          DownloadStateTransitionPolicy.canTransition(
            from: from,
            to: DownloadStatus.cancelled,
            capabilities: DownloadCapabilities.none,
          ),
          isTrue,
          reason: '$from -> cancelled',
        );
      }
    });

    test('ensureTransition throws a typed exception for invalid changes', () {
      expect(
        () => DownloadStateTransitionPolicy.ensureTransition(
          from: DownloadStatus.downloading,
          to: DownloadStatus.queued,
          capabilities: fullCapabilities,
        ),
        throwsA(
          isA<InvalidDownloadStateTransitionException>()
              .having((error) => error.from, 'from', DownloadStatus.downloading)
              .having((error) => error.to, 'to', DownloadStatus.queued)
              .having((error) => error.isRetry, 'isRetry', isFalse),
        ),
      );
      expect(
        () => DownloadStateTransitionPolicy.ensureTransition(
          from: DownloadStatus.downloading,
          to: DownloadStatus.completed,
          capabilities: DownloadCapabilities.none,
        ),
        returnsNormally,
      );
    });
  });
}
