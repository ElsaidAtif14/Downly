import 'package:downly/features/download_engine/domain/values/download_numeric_limits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadNumericLimits', () {
    test('accepts non-negative safe integer boundaries', () {
      expect(DownloadNumericLimits.requireNonNegative(0, 'generation'), 0);
      expect(DownloadNumericLimits.requireNonNegative(1, 'generation'), 1);
      expect(
        DownloadNumericLimits.requireNonNegative(
          DownloadNumericLimits.maxSafeInteger,
          'generation',
        ),
        DownloadNumericLimits.maxSafeInteger,
      );
    });

    test('rejects negative and overflowing non-negative integers', () {
      expect(
        () => DownloadNumericLimits.requireNonNegative(-1, 'generation'),
        throwsRangeError,
      );
      expect(
        () => DownloadNumericLimits.requireNonNegative(
          DownloadNumericLimits.maxSafeInteger + 1,
          'generation',
        ),
        throwsRangeError,
      );
    });

    test('accepts positive safe integer boundaries', () {
      expect(DownloadNumericLimits.requirePositive(1, 'schemaVersion'), 1);
      expect(
        DownloadNumericLimits.requirePositive(
          DownloadNumericLimits.maxSafeInteger,
          'schemaVersion',
        ),
        DownloadNumericLimits.maxSafeInteger,
      );
    });

    test('rejects zero, negative, and overflowing positive integers', () {
      for (final value in [0, -1, DownloadNumericLimits.maxSafeInteger + 1]) {
        expect(
          () => DownloadNumericLimits.requirePositive(value, 'schemaVersion'),
          throwsRangeError,
          reason: '$value must be rejected',
        );
      }
    });
  });
}
