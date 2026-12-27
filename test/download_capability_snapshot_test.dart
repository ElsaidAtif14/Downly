import 'package:downly/features/download_engine/data/persistence/models/download_capability_snapshot.dart';
import 'package:downly/features/download_engine/domain/entities/download_capabilities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadCapabilitySnapshot', () {
    test('preserves diagnostic flags from runtime capabilities', () {
      const capabilities = DownloadCapabilities(
        canPause: true,
        canResume: false,
        supportsRangeRequests: true,
      );

      final snapshot = DownloadCapabilitySnapshot.fromCapabilities(
        capabilities,
      );

      expect(snapshot.canPause, isTrue);
      expect(snapshot.canResume, isFalse);
      expect(snapshot.supportsRangeRequests, isTrue);

      const defaults = DownloadCapabilitySnapshot();
      expect(defaults.canPause, isFalse);
      expect(defaults.canResume, isFalse);
      expect(defaults.supportsRangeRequests, isFalse);
    });

    test('implements equality and hashCode from all flags', () {
      const first = DownloadCapabilitySnapshot(
        canPause: true,
        canResume: true,
        supportsRangeRequests: false,
      );
      const same = DownloadCapabilitySnapshot(
        canPause: true,
        canResume: true,
        supportsRangeRequests: false,
      );
      const different = DownloadCapabilitySnapshot(
        canPause: true,
        canResume: true,
        supportsRangeRequests: true,
      );

      expect(first, same);
      expect(first.hashCode, same.hashCode);
      expect(first, isNot(different));
    });

    test(
      'remains diagnostic data rather than runtime capability authority',
      () {
        final snapshot = DownloadCapabilitySnapshot.fromCapabilities(
          const DownloadCapabilities(canPause: true),
        );

        expect(snapshot, isNot(isA<DownloadCapabilities>()));
        expect(snapshot, isNot(DownloadCapabilities.none));
      },
    );
  });
}
