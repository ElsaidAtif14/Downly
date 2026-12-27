import 'package:downly/features/download_engine/domain/entities/download_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadProgress', () {
    test('calculates fraction and remaining bytes with a known total', () {
      final progress = DownloadProgress(receivedBytes: 256, totalBytes: 1024);

      expect(progress.hasKnownTotal, isTrue);
      expect(progress.fraction, 0.25);
      expect(progress.remainingBytes, 768);
    });

    test('supports an unknown total without fabricating a percentage', () {
      final progress = DownloadProgress(receivedBytes: 512);

      expect(progress.hasKnownTotal, isFalse);
      expect(progress.totalBytes, isNull);
      expect(progress.fraction, isNull);
      expect(progress.remainingBytes, isNull);

      final updated = progress.withReceivedBytes(1024);
      expect(updated.receivedBytes, 1024);
      expect(updated.totalBytes, isNull);
      expect(updated.fraction, isNull);
    });

    test('treats a known zero-byte total as a full byte ratio', () {
      final progress = DownloadProgress(receivedBytes: 0, totalBytes: 0);

      expect(progress.fraction, 1);
      expect(progress.remainingBytes, 0);
    });

    test('updates received bytes immutably while preserving the total', () {
      final original = DownloadProgress(receivedBytes: 100, totalBytes: 400);
      final updated = original.withReceivedBytes(200);

      expect(original.receivedBytes, 100);
      expect(original.fraction, 0.25);
      expect(updated.receivedBytes, 200);
      expect(updated.totalBytes, 400);
      expect(updated.fraction, 0.5);
      expect(updated, isNot(equals(original)));
    });

    test(
      'rejects negative values and received bytes above the known total',
      () {
        expect(() => DownloadProgress(receivedBytes: -1), throwsArgumentError);
        expect(
          () => DownloadProgress(receivedBytes: 0, totalBytes: -1),
          throwsArgumentError,
        );
        expect(
          () => DownloadProgress(receivedBytes: 11, totalBytes: 10),
          throwsArgumentError,
        );
        expect(
          () => DownloadProgress(receivedBytes: 10, totalBytes: 10),
          returnsNormally,
        );
      },
    );
  });
}
