import 'package:downly/features/download_engine/data/persistence/models/snapshot_envelope.dart';
import 'package:downly/features/download_engine/domain/values/download_numeric_limits.dart';
import 'package:flutter_test/flutter_test.dart';

const _validChecksum =
    '0123456789abcdef0123456789abcdef'
    '0123456789abcdef0123456789abcdef';
final _writtenAt = DateTime.utc(2026, 1, 1, 12);

SnapshotEnvelope _envelope({
  int schemaVersion = 1,
  int generation = 0,
  DateTime? writtenAt,
  String checksumSha256 = _validChecksum,
  String canonicalPayloadJson = '{"tasks":[],"queue":{}}',
}) {
  return SnapshotEnvelope(
    schemaVersion: schemaVersion,
    generation: generation,
    writtenAt: writtenAt ?? _writtenAt,
    checksumSha256: checksumSha256,
    canonicalPayloadJson: canonicalPayloadJson,
  );
}

void main() {
  group('SnapshotEnvelope', () {
    test(
      'accepts schemaVersion positive boundaries and rejects invalid values',
      () {
        expect(_envelope(schemaVersion: 1).schemaVersion, 1);
        expect(
          _envelope(schemaVersion: DownloadNumericLimits.maxSafeInteger)
              .schemaVersion,
          DownloadNumericLimits.maxSafeInteger,
        );

        for (final schemaVersion in [
          0,
          -1,
          DownloadNumericLimits.maxSafeInteger + 1,
        ]) {
          expect(
            () => _envelope(schemaVersion: schemaVersion),
            throwsRangeError,
            reason: 'schemaVersion $schemaVersion',
          );
        }
      },
    );

    test('accepts generation boundaries and rejects invalid values', () {
      expect(_envelope(generation: 0).generation, 0);
      expect(
        _envelope(generation: DownloadNumericLimits.maxSafeInteger).generation,
        DownloadNumericLimits.maxSafeInteger,
      );

      for (final generation in [-1, DownloadNumericLimits.maxSafeInteger + 1]) {
        expect(
          () => _envelope(generation: generation),
          throwsRangeError,
          reason: 'generation $generation',
        );
      }
    });

    test('requires a UTC writtenAt timestamp', () {
      final utc = DateTime.utc(2026, 1, 2, 3, 4, 5);
      expect(_envelope(writtenAt: utc).writtenAt, utc);
      expect(
        () => _envelope(writtenAt: DateTime(2026, 1, 2, 3, 4, 5)),
        throwsArgumentError,
      );
    });

    test('validates the checksum as 64 lowercase hexadecimal characters', () {
      const checksum = _validChecksum;
      expect(_envelope(checksumSha256: checksum).checksumSha256, checksum);

      for (final invalidChecksum in [
        '',
        checksum.substring(0, 63),
        '${checksum}0',
        checksum.toUpperCase(),
        'g${checksum.substring(1)}',
        '${checksum.substring(1)} ',
      ]) {
        expect(
          () => _envelope(checksumSha256: invalidChecksum),
          throwsArgumentError,
          reason: invalidChecksum,
        );
      }
    });

    test('requires a non-empty canonical JSON string and preserves it', () {
      const payload = '{"b":2,"a":1}';
      const suppliedChecksum =
          '00000000000000000000000000000000'
          '00000000000000000000000000000000';
      final envelope = _envelope(
        checksumSha256: suppliedChecksum,
        canonicalPayloadJson: payload,
      );

      expect(envelope.canonicalPayloadJson, isA<String>());
      expect(envelope.canonicalPayloadJson, payload);
      expect(envelope.checksumSha256, suppliedChecksum);
      expect(() => _envelope(canonicalPayloadJson: ''), throwsArgumentError);
    });

    test('implements equality and hashCode for all fields', () {
      final first = _envelope();
      final same = _envelope();

      expect(first, same);
      expect(first.hashCode, same.hashCode);

      final variants = [
        _envelope(schemaVersion: 2),
        _envelope(generation: 1),
        _envelope(writtenAt: DateTime.utc(2026, 1, 1, 13)),
        _envelope(
          checksumSha256:
              'ffffffffffffffffffffffffffffffff'
              'ffffffffffffffffffffffffffffffff',
        ),
        _envelope(canonicalPayloadJson: '{"tasks":[]}'),
      ];
      for (final variant in variants) {
        expect(first, isNot(variant));
      }
    });
  });
}
