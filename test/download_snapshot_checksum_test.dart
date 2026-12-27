import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_checksum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadSnapshotChecksum', () {
    test('computes known SHA-256 vectors', () {
      expect(
        DownloadSnapshotChecksum.compute(''),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        DownloadSnapshotChecksum.compute('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('hashes exactly the UTF-8 bytes of the supplied string', () {
      expect(
        DownloadSnapshotChecksum.compute('é'),
        '4a99557e4033c3539de2eb65472017cad5f9557f7a0625a09f1c3f6e2ba69c4c',
      );
      expect(
        DownloadSnapshotChecksum.compute('{"a":"café"}'),
        'e3c598cda7afb08d1ddede0a770feb8db4312dece093d15449a1856192c34a2f',
      );

      final canonical = DownloadSnapshotChecksum.compute('{"a":1}');
      expect(DownloadSnapshotChecksum.compute(' {"a":1}'), isNot(canonical));
      expect(DownloadSnapshotChecksum.compute('{"a":1} '), isNot(canonical));
      expect(DownloadSnapshotChecksum.compute('{"a":1}\n'), isNot(canonical));
      expect(
        DownloadSnapshotChecksum.compute('{"a":1}\uFEFF'),
        isNot(canonical),
      );
    });

    test('always returns 64 lowercase hexadecimal characters', () {
      for (final input in ['', 'abc', '{"a":1}', 'é', '😀']) {
        final checksum = DownloadSnapshotChecksum.compute(input);
        expect(checksum, hasLength(DownloadSnapshotChecksum.sha256HexLength));
        expect(checksum, hasLength(64));
        expect(DownloadSnapshotChecksum.isValidSha256Hex(checksum), isTrue);
        expect(checksum, matches(RegExp(r'^[0-9a-f]{64}$')));
      }
    });

    test('validates strict lowercase hexadecimal checksum format', () {
      const lowercase =
          '0123456789abcdef0123456789abcdef'
          '0123456789abcdef0123456789abcdef';
      final zeros64 = ''.padLeft(64, '0');
      final zeros63 = ''.padLeft(63, '0');
      expect(lowercase, hasLength(64));
      expect(DownloadSnapshotChecksum.isValidSha256Hex(lowercase), isTrue);

      final invalid = <String>[
        '',
        zeros63,
        '${zeros64}0',
        lowercase.toUpperCase(),
        '${lowercase.substring(1)}g',
        ' ${lowercase.substring(1)}',
        '${lowercase.substring(1)} ',
        '${lowercase.substring(1)}\n',
        ''.padLeft(64, 'g'),
        '${''.padLeft(63, '0')}G',
      ];
      for (final checksum in invalid) {
        expect(
          DownloadSnapshotChecksum.isValidSha256Hex(checksum),
          isFalse,
          reason: 'checksum "$checksum" must be rejected',
        );
      }
    });

    test('verifies exact matches and well-formed mismatches', () {
      const payload = '{"a":"café"}';
      final checksum = DownloadSnapshotChecksum.compute(payload);
      final zeros64 = ''.padLeft(64, '0');

      expect(
        DownloadSnapshotChecksum.verify(
          canonicalPayloadJson: payload,
          checksumSha256: checksum,
        ),
        isTrue,
      );
      expect(
        DownloadSnapshotChecksum.verify(
          canonicalPayloadJson: '$payload\n',
          checksumSha256: checksum,
        ),
        isFalse,
      );
      expect(
        DownloadSnapshotChecksum.verify(
          canonicalPayloadJson: payload,
          checksumSha256: zeros64,
        ),
        isFalse,
      );
    });

    test('rejects malformed checksums in verify with ArgumentError', () {
      final zeros63 = ''.padLeft(63, '0');
      final malformed = <String>[
        '',
        zeros63,
        '${zeros63}00',
        ''.padLeft(64, 'A'),
        ''.padLeft(64, 'g'),
        ' ${''.padLeft(62, '0')}',
      ];
      for (final checksum in malformed) {
        expect(
          () => DownloadSnapshotChecksum.verify(
            canonicalPayloadJson: '{}',
            checksumSha256: checksum,
          ),
          throwsArgumentError,
          reason: 'checksum "$checksum" must be rejected',
        );
      }
    });
  });
}
