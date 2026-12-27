import 'dart:math' as math;

import '../entities/download_failure.dart';
import '../entities/download_task.dart';
import '../enums/download_status.dart';

/// Bounded retry and exponential-backoff policy for failed downloads.
///
/// Only retryable transient failures are eligible. Permanent HTTP/client
/// errors are never retried automatically.
class DownloadRetryPolicy {
  factory DownloadRetryPolicy({
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 2),
    Duration maxDelay = const Duration(minutes: 5),
    double backoffMultiplier = 2,
  }) {
    if (maxRetries < 0) {
      throw ArgumentError.value(
        maxRetries,
        'maxRetries',
        'must not be negative',
      );
    }
    if (initialDelay.isNegative) {
      throw ArgumentError.value(
        initialDelay,
        'initialDelay',
        'must not be negative',
      );
    }
    if (maxDelay < initialDelay) {
      throw ArgumentError('maxDelay must not be shorter than initialDelay.');
    }
    if (!backoffMultiplier.isFinite || backoffMultiplier < 1) {
      throw ArgumentError.value(
        backoffMultiplier,
        'backoffMultiplier',
        'must be a finite number of at least 1',
      );
    }
    return DownloadRetryPolicy._(
      maxRetries: maxRetries,
      initialDelay: initialDelay,
      maxDelay: maxDelay,
      backoffMultiplier: backoffMultiplier,
    );
  }

  const DownloadRetryPolicy._({
    required this.maxRetries,
    required this.initialDelay,
    required this.maxDelay,
    required this.backoffMultiplier,
  });

  /// Maximum number of retries allowed after the initial failed attempt.
  final int maxRetries;

  /// Delay before the first retry.
  final Duration initialDelay;

  /// Upper bound for any retry delay.
  final Duration maxDelay;

  /// Multiplier applied for each subsequent retry.
  final double backoffMultiplier;

  /// Whether [failure] is eligible for automatic retry.
  bool isRetryableFailure(DownloadFailure? failure) {
    if (failure == null || !failure.isRetryable) return false;
    final statusCode = failure.httpStatusCode;
    return statusCode == null ||
        DownloadFailure.isRetryableHttpStatusCode(statusCode);
  }

  /// Whether [task] may be explicitly retried within the retry limit.
  bool canRetry(DownloadTask task) {
    if (task.status != DownloadStatus.failed) return false;
    if (task.retryCount >= maxRetries) return false;
    return isRetryableFailure(task.failure);
  }

  /// Delay before the next retry of [task], or null when retry is denied.
  Duration? nextDelay(DownloadTask task) {
    if (!canRetry(task)) return null;
    return delayForRetry(task.retryCount);
  }

  /// Exponential delay for zero-based [retryCount], clamped to [maxDelay].
  Duration delayForRetry(int retryCount) {
    if (retryCount < 0) {
      throw RangeError.value(retryCount, 'retryCount', 'must not be negative');
    }
    final initialMicros = initialDelay.inMicroseconds;
    final maxMicros = maxDelay.inMicroseconds;
    if (initialMicros == 0 ||
        initialMicros >= maxMicros ||
        backoffMultiplier == 1) {
      return Duration(microseconds: math.min(initialMicros, maxMicros));
    }

    final maxRatio = maxMicros / initialMicros;
    final factor = math.pow(backoffMultiplier, retryCount).toDouble();
    if (!factor.isFinite || factor >= maxRatio) {
      return Duration(microseconds: maxMicros);
    }
    final micros = (initialMicros * factor).round();
    return Duration(microseconds: math.min(micros, maxMicros));
  }
}
