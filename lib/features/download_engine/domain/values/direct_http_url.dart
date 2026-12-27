/// Validation helpers for direct, unauthenticated HTTP(S) download URLs.
///
/// Validation is purely syntactic; it never performs network requests.
abstract final class DirectHttpUrl {
  static final RegExp _forbiddenCharacters = RegExp(r'[\s\x00-\x1F\x7F]');
  static final RegExp _invalidPercentEscape = RegExp(r'%(?![0-9A-Fa-f]{2})');
  static final RegExp _authorityPrefix = RegExp(r'^[A-Za-z][A-Za-z0-9+.-]*://');
  static final RegExp _digitsOnly = RegExp(r'^[0-9]+$');

  /// Parses and validates a raw direct download URL.
  ///
  /// Surrounding whitespace is trimmed, but embedded whitespace and control
  /// characters are rejected. Every `%` must introduce two hexadecimal digits
  /// in the original input. Explicit ports must be numeric values from 1
  /// through 65535. Only absolute `http` and `https` URLs with a host and
  /// without embedded credentials are accepted.
  static Uri parse(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Download URL must not be empty.');
    }
    if (_forbiddenCharacters.hasMatch(trimmed)) {
      throw const FormatException(
        'Download URL must not contain whitespace or control characters.',
      );
    }
    if (_invalidPercentEscape.hasMatch(trimmed)) {
      throw const FormatException(
        'Download URL contains malformed percent-encoding.',
      );
    }
    _validateExplicitPort(trimmed);

    final parsed = Uri.tryParse(trimmed);
    if (parsed == null) {
      throw const FormatException('Download URL is malformed.');
    }
    return validate(parsed);
  }

  /// Validates an already parsed direct download URL.
  static Uri validate(Uri uri) {
    if (!uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const FormatException(
        'Download URL must use the http or https scheme.',
      );
    }
    if (!uri.hasAuthority || uri.host.isEmpty) {
      throw const FormatException('Download URL must include a host.');
    }
    if (uri.userInfo.isNotEmpty) {
      throw const FormatException(
        'Download URL must not contain embedded credentials.',
      );
    }
    if (uri.hasPort && (uri.port < 1 || uri.port > 65535)) {
      throw const FormatException(
        'Download URL port must be between 1 and 65535.',
      );
    }
    return uri;
  }

  static void _validateExplicitPort(String rawUrl) {
    final prefix = _authorityPrefix.firstMatch(rawUrl);
    if (prefix == null) return;

    final authorityStart = prefix.end;
    var authorityEnd = rawUrl.length;
    for (final terminator in const ['/', '?', '#']) {
      final index = rawUrl.indexOf(terminator, authorityStart);
      if (index != -1 && index < authorityEnd) {
        authorityEnd = index;
      }
    }
    if (authorityEnd <= authorityStart) return;

    final authority = rawUrl.substring(authorityStart, authorityEnd);
    final atIndex = authority.lastIndexOf('@');
    final hostPort = atIndex == -1
        ? authority
        : authority.substring(atIndex + 1);

    final String portText;
    if (hostPort.startsWith('[')) {
      final closingBracket = hostPort.indexOf(']');
      if (closingBracket == -1) return;
      final remainder = hostPort.substring(closingBracket + 1);
      if (!remainder.startsWith(':')) return;
      portText = remainder.substring(1);
    } else {
      final colonIndex = hostPort.lastIndexOf(':');
      if (colonIndex == -1) return;
      portText = hostPort.substring(colonIndex + 1);
    }

    if (portText.isEmpty || !_digitsOnly.hasMatch(portText)) {
      throw const FormatException('Download URL port must be a numeric value.');
    }
    final port = int.tryParse(portText);
    if (port == null || port < 1 || port > 65535) {
      throw const FormatException(
        'Download URL port must be between 1 and 65535.',
      );
    }
  }
}
