import 'dart:collection';

/// Deterministic JSON writer for approved canonical JSON values.
///
/// Supported values are `null`, [bool], [int] within the approved safe
/// integer range, [String], [List], and [Map] with [String] keys only.
/// Floating-point values are never accepted.
abstract final class CanonicalJsonWriter {
  static const int _maxSafeInteger = 9007199254740991;

  /// Returns the deterministic canonical JSON representation of [value].
  ///
  /// Object keys are emitted in ascending [String.compareTo] order. Arrays
  /// preserve their original order. Unsorted or differently inserted maps
  /// produce identical output for equivalent content.
  ///
  /// Throws [ArgumentError] for out-of-range integers, unsupported value
  /// types, non-string map keys, and cyclic collection structures.
  static String encode(Object? value) {
    final buffer = StringBuffer();
    _writeValue(buffer, value, HashSet<Object>.identity());
    return buffer.toString();
  }

  static void _writeValue(
    StringBuffer buffer,
    Object? value,
    Set<Object> activeContainers,
  ) {
    if (value == null) {
      buffer.write('null');
      return;
    }
    if (value is bool) {
      buffer.write(value ? 'true' : 'false');
      return;
    }
    if (value is int) {
      if (value < -_maxSafeInteger || value > _maxSafeInteger) {
        throw ArgumentError.value(
          value,
          'value',
          'must be an integer from -$_maxSafeInteger through $_maxSafeInteger',
        );
      }
      buffer.write(value.toString());
      return;
    }
    if (value is double) {
      throw ArgumentError.value(
        value,
        'value',
        'floating-point JSON values are not supported',
      );
    }
    if (value is String) {
      _writeString(buffer, value);
      return;
    }
    if (value is List) {
      if (!activeContainers.add(value)) {
        throw ArgumentError(
          'Canonical JSON structures must not contain cycles.',
        );
      }
      try {
        buffer.write('[');
        for (var index = 0; index < value.length; index++) {
          if (index > 0) buffer.write(',');
          _writeValue(buffer, value[index], activeContainers);
        }
        buffer.write(']');
      } finally {
        activeContainers.remove(value);
      }
      return;
    }
    if (value is Map) {
      if (!activeContainers.add(value)) {
        throw ArgumentError(
          'Canonical JSON structures must not contain cycles.',
        );
      }
      try {
        final entries = <MapEntry<String, Object?>>[];
        for (final entry in value.entries) {
          final key = entry.key;
          if (key is! String) {
            throw ArgumentError.value(
              key,
              'value',
              'JSON object keys must be strings',
            );
          }
          entries.add(MapEntry<String, Object?>(key, entry.value));
        }
        entries.sort((first, second) => first.key.compareTo(second.key));
        buffer.write('{');
        for (var index = 0; index < entries.length; index++) {
          if (index > 0) buffer.write(',');
          _writeString(buffer, entries[index].key);
          buffer.write(':');
          _writeValue(buffer, entries[index].value, activeContainers);
        }
        buffer.write('}');
      } finally {
        activeContainers.remove(value);
      }
      return;
    }
    throw ArgumentError.value(
      value,
      'value',
      'unsupported canonical JSON value type',
    );
  }

  static void _writeString(StringBuffer buffer, String value) {
    buffer.write('"');
    for (var index = 0; index < value.length; index++) {
      final codeUnit = value.codeUnitAt(index);
      if (codeUnit == 0x22) {
        buffer.write(r'\"');
      } else if (codeUnit == 0x5C) {
        buffer.write(r'\\');
      } else if (codeUnit == 0x08) {
        buffer.write(r'\b');
      } else if (codeUnit == 0x09) {
        buffer.write(r'\t');
      } else if (codeUnit == 0x0A) {
        buffer.write(r'\n');
      } else if (codeUnit == 0x0C) {
        buffer.write(r'\f');
      } else if (codeUnit == 0x0D) {
        buffer.write(r'\r');
      } else if (codeUnit <= 0x1F) {
        buffer.write(r'\u00');
        buffer.write(codeUnit.toRadixString(16).padLeft(2, '0'));
      } else if (codeUnit >= 0xD800 && codeUnit <= 0xDBFF) {
        final hasLowSurrogate = index + 1 < value.length;
        final nextCodeUnit = hasLowSurrogate ? value.codeUnitAt(index + 1) : 0;
        if (nextCodeUnit < 0xDC00 || nextCodeUnit > 0xDFFF) {
          throw const FormatException(
            'JSON strings must not contain unpaired UTF-16 surrogates.',
          );
        }
        buffer.writeCharCode(codeUnit);
        buffer.writeCharCode(nextCodeUnit);
        index++;
      } else if (codeUnit >= 0xDC00 && codeUnit <= 0xDFFF) {
        throw const FormatException(
          'JSON strings must not contain unpaired UTF-16 surrogates.',
        );
      } else {
        buffer.writeCharCode(codeUnit);
      }
    }
    buffer.write('"');
  }
}
