import 'package:downly/features/download_engine/domain/entities/download_failure.dart';
import 'package:downly/features/download_engine/domain/enums/download_status.dart';
import 'package:downly/features/download_engine/domain/policies/download_retry_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

void main() {
  group('DownloadFailure HTTP classification', () {
    test('marks transient HTTP statuses as retryable', () {
      for (final statusCode in [408, 429, 500, 502, 503, 504]) {
        final failure = DownloadFailure.http(statusCode);
        expect(failure.isRetryable, isTrue, reason: 'HTTP $statusCode');
        expect(failure.httpStatusCode, statusCode);
        expect(failure.code, 'http_$statusCode');
      }
    });

    test(
      'marks permanent client and non-transient server errors as permanent',
      () {
        for (final statusCode in [
          400,
          401,
          403,
          404,
          409,
          410,
          422,
          501,
          505,
        ]) {
          final failure = DownloadFailure.http(statusCode);
          expect(failure.isRetryable, isFalse, reason: 'HTTP $statusCode');
          expect(failure.httpStatusCode, statusCode);
        }
      },
    );

    test('rejects inconsistent retryability flags for HTTP failures', () {
      expect(
        () => DownloadFailure(
          code: 'http_404',
          message: 'Missing',
          isRetryable: true,
          httpStatusCode: 404,
        ),
        throwsArgumentError,
      );
      expect(
        () => DownloadFailure(
          code: 'http_503',
          message: 'Unavailable',
          isRetryable: false,
          httpStatusCode: 503,
        ),
        throwsArgumentError,
      );
    });

    test('provides retryable network and permanent failure factories', () {
      final network = DownloadFailure.network();
      expect(network.isRetryable, isTrue);
      expect(network.httpStatusCode, isNull);

      final permanent = DownloadFailure.permanent(
        code: 'destination_denied',
        message: 'Storage permission was denied.',
      );
      expect(permanent.isRetryable, isFalse);
    });

    test('validates failure fields and HTTP status ranges', () {
      expect(
        () => DownloadFailure(code: ' ', message: 'x', isRetryable: false),
        throwsArgumentError,
      );
      expect(
        () => DownloadFailure(code: 'x', message: ' ', isRetryable: false),
        throwsArgumentError,
      );
      expect(() => DownloadFailure.http(99), throwsRangeError);
      expect(() => DownloadFailure.http(600), throwsRangeError);
      expect(
        () => DownloadFailure(
          code: 'x',
          message: 'y',
          isRetryable: false,
          httpStatusCode: 99,
        ),
        throwsRangeError,
      );
    });
  });

  group('DownloadRetryPolicy', () {
    test('allows retryable failures and rejects permanent ones', () {
      final policy = DownloadRetryPolicy();

      expect(
        policy.canRetry(testFailedTask(failure: DownloadFailure.http(503))),
        isTrue,
      );
      expect(
        policy.canRetry(testFailedTask(failure: DownloadFailure.http(429))),
        isTrue,
      );
      expect(
        policy.canRetry(testFailedTask(failure: DownloadFailure.network())),
        isTrue,
      );
      for (final statusCode in [400, 401, 403, 404, 422, 501]) {
        expect(
          policy.canRetry(
            testFailedTask(failure: DownloadFailure.http(statusCode)),
          ),
          isFalse,
          reason: 'HTTP $statusCode',
        );
      }
      expect(
        policy.isRetryableFailure(
          DownloadFailure.permanent(
            code: 'invalid_destination',
            message: 'Destination is unavailable.',
          ),
        ),
        isFalse,
      );
    });

    test('never retries non-failed tasks', () {
      final policy = DownloadRetryPolicy();

      for (final status in [
        DownloadStatus.queued,
        DownloadStatus.downloading,
        DownloadStatus.paused,
        DownloadStatus.completed,
        DownloadStatus.cancelled,
      ]) {
        expect(
          policy.canRetry(testTask(status: status)),
          isFalse,
          reason: status.name,
        );
        expect(policy.nextDelay(testTask(status: status)), isNull);
      }
    });

    test('enforces the bounded retry limit', () {
      final policy = DownloadRetryPolicy(maxRetries: 3);

      for (final retryCount in [0, 1, 2]) {
        expect(
          policy.canRetry(testFailedTask(retryCount: retryCount)),
          isTrue,
          reason: 'retryCount $retryCount',
        );
      }
      expect(policy.canRetry(testFailedTask(retryCount: 3)), isFalse);
      expect(policy.canRetry(testFailedTask(retryCount: 4)), isFalse);
      expect(policy.nextDelay(testFailedTask(retryCount: 3)), isNull);

      final noRetries = DownloadRetryPolicy(maxRetries: 0);
      expect(noRetries.canRetry(testFailedTask(retryCount: 0)), isFalse);
    });

    test('computes bounded exponential backoff', () {
      final policy = DownloadRetryPolicy(
        initialDelay: const Duration(seconds: 2),
        maxDelay: const Duration(seconds: 10),
        backoffMultiplier: 2,
      );

      expect(policy.delayForRetry(0), const Duration(seconds: 2));
      expect(policy.delayForRetry(1), const Duration(seconds: 4));
      expect(policy.delayForRetry(2), const Duration(seconds: 8));
      expect(policy.delayForRetry(3), const Duration(seconds: 10));
      expect(policy.delayForRetry(100), const Duration(seconds: 10));
      expect(
        policy.nextDelay(testFailedTask(retryCount: 1)),
        const Duration(seconds: 4),
      );
    });

    test('supports fractional multipliers, zero delay, and capped delays', () {
      final fractional = DownloadRetryPolicy(
        initialDelay: const Duration(milliseconds: 100),
        maxDelay: const Duration(milliseconds: 500),
        backoffMultiplier: 1.5,
      );
      expect(fractional.delayForRetry(0), const Duration(milliseconds: 100));
      expect(fractional.delayForRetry(1), const Duration(milliseconds: 150));
      expect(fractional.delayForRetry(2), const Duration(milliseconds: 225));
      expect(fractional.delayForRetry(20), const Duration(milliseconds: 500));

      final zero = DownloadRetryPolicy(
        initialDelay: Duration.zero,
        maxDelay: const Duration(seconds: 1),
      );
      expect(zero.delayForRetry(5), Duration.zero);

      final constant = DownloadRetryPolicy(
        initialDelay: const Duration(seconds: 3),
        maxDelay: const Duration(seconds: 30),
        backoffMultiplier: 1,
      );
      expect(constant.delayForRetry(10), const Duration(seconds: 3));
    });

    test('validates policy configuration and retry indexes', () {
      expect(() => DownloadRetryPolicy(maxRetries: -1), throwsArgumentError);
      expect(
        () => DownloadRetryPolicy(initialDelay: const Duration(seconds: -1)),
        throwsArgumentError,
      );
      expect(
        () => DownloadRetryPolicy(
          initialDelay: const Duration(seconds: 5),
          maxDelay: const Duration(seconds: 4),
        ),
        throwsArgumentError,
      );
      expect(
        () => DownloadRetryPolicy(backoffMultiplier: 0.5),
        throwsArgumentError,
      );
      expect(
        () => DownloadRetryPolicy(backoffMultiplier: double.nan),
        throwsArgumentError,
      );
      expect(
        () => DownloadRetryPolicy(backoffMultiplier: double.infinity),
        throwsArgumentError,
      );

      final policy = DownloadRetryPolicy();
      expect(() => policy.delayForRetry(-1), throwsRangeError);
    });
  });
}
