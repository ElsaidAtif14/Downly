import 'dart:convert';

import 'package:crypto/crypto.dart';

/// SHA-256 checksum support for canonical snapshot payload JSON.
///
/// The checksum preimage is exactly the UTF-8 bytes of the supplied
/// [canonicalPayloadJson]. No envelope metadata, BOM, newline, or framing is
/// added. Digests are represented as 64 lowercase hexadecimal characters.
abstract final class DownloadSnapshotChecksum {
  /// Length of a lowercase hexadecimal SHA-256 digest.
  static const int sha256HexLength = 64;

  /// Computes the lowercase SHA-256 digest of the UTF-8 bytes of
  /// [canonicalPayloadJson].
  static String compute(String canonicalPayloadJson) {
    final digest = sha256.convert(utf8.encode(canonicalPayloadJson));
    final buffer = StringBuffer();
    for (final byte in digest.bytes) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  /// Returns whether [checksumSha256] is exactly 64 lowercase hexadecimal
  /// characters.
  static bool isValidSha256Hex(String checksumSha256) {
    if (checksumSha256.length != sha256HexLength) return false;
    for (final codeUnit in checksumSha256.codeUnits) {
      final isDigit = codeUnit >= 0x30 && codeUnit <= 0x39;
      final isLowercaseHexLetter = codeUnit >= 0x61 && codeUnit <= 0x66;
      if (!isDigit && !isLowercaseHexLetter) return false;
    }
    return true;
  }

  /// Verifies [checksumSha256] against the computed digest of
  /// [canonicalPayloadJson].
  ///
  /// Throws [ArgumentError] when [checksumSha256] is not exactly 64 lowercase
  /// hexadecimal characters. Returns `false` for a well-formed checksum that
  /// does not match.
  static bool verify({
    required String canonicalPayloadJson,
    required String checksumSha256,
  }) {
    if (!isValidSha256Hex(checksumSha256)) {
      throw ArgumentError.value(
        checksumSha256,
        'checksumSha256',
        'must be exactly 64 lowercase hexadecimal characters',
      );
    }
    return compute(canonicalPayloadJson) == checksumSha256;
  }
}
