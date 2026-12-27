import '../../../domain/values/download_numeric_limits.dart';

/// Immutable snapshot envelope metadata and serialized payload holder.
///
/// This model stores the canonical payload as an opaque immutable [String].
/// It does not parse JSON, calculate checksums, format timestamps, or select
/// storage slots.
class SnapshotEnvelope {
  factory SnapshotEnvelope({
    required int schemaVersion,
    required int generation,
    required DateTime writtenAt,
    required String checksumSha256,
    required String canonicalPayloadJson,
  }) {
    DownloadNumericLimits.requirePositive(schemaVersion, 'schemaVersion');
    DownloadNumericLimits.requireNonNegative(generation, 'generation');
    if (!writtenAt.isUtc) {
      throw ArgumentError.value(writtenAt, 'writtenAt', 'must be in UTC');
    }
    _validateSha256Checksum(checksumSha256);
    if (canonicalPayloadJson.isEmpty) {
      throw ArgumentError.value(
        canonicalPayloadJson,
        'canonicalPayloadJson',
        'must not be empty',
      );
    }

    return SnapshotEnvelope._(
      schemaVersion: schemaVersion,
      generation: generation,
      writtenAt: writtenAt,
      checksumSha256: checksumSha256,
      canonicalPayloadJson: canonicalPayloadJson,
    );
  }

  const SnapshotEnvelope._({
    required this.schemaVersion,
    required this.generation,
    required this.writtenAt,
    required this.checksumSha256,
    required this.canonicalPayloadJson,
  });

  /// Positive persisted schema version.
  final int schemaVersion;

  /// Non-negative committed generation.
  final int generation;

  /// UTC instant when this envelope was written.
  final DateTime writtenAt;

  /// Lowercase hexadecimal SHA-256 checksum supplied for the payload.
  final String checksumSha256;

  /// Canonical serialized payload retained only as an immutable string.
  final String canonicalPayloadJson;

  static void _validateSha256Checksum(String checksum) {
    if (checksum.length != 64) {
      throw ArgumentError.value(
        checksum,
        'checksumSha256',
        'must be exactly 64 lowercase hexadecimal characters',
      );
    }
    for (final codeUnit in checksum.codeUnits) {
      final isDigit = codeUnit >= 0x30 && codeUnit <= 0x39;
      final isLowercaseHexLetter = codeUnit >= 0x61 && codeUnit <= 0x66;
      if (!isDigit && !isLowercaseHexLetter) {
        throw ArgumentError.value(
          checksum,
          'checksumSha256',
          'must be exactly 64 lowercase hexadecimal characters',
        );
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SnapshotEnvelope &&
      other.schemaVersion == schemaVersion &&
      other.generation == generation &&
      other.writtenAt == writtenAt &&
      other.checksumSha256 == checksumSha256 &&
      other.canonicalPayloadJson == canonicalPayloadJson;

  @override
  int get hashCode => Object.hash(
    schemaVersion,
    generation,
    writtenAt,
    checksumSha256,
    canonicalPayloadJson,
  );

  @override
  String toString() =>
      'SnapshotEnvelope(schemaVersion: $schemaVersion, '
      'generation: $generation, writtenAt: $writtenAt, '
      'checksumSha256: $checksumSha256)';
}
