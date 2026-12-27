/// Structured, user-safe description of a failed download attempt.
class DownloadFailure {
  factory DownloadFailure({
    required String code,
    required String message,
    required bool isRetryable,
    int? httpStatusCode,
  }) {
    final normalizedCode = code.trim();
    final normalizedMessage = message.trim();
    if (normalizedCode.isEmpty) {
      throw ArgumentError.value(code, 'code', 'must not be empty');
    }
    if (normalizedMessage.isEmpty) {
      throw ArgumentError.value(message, 'message', 'must not be empty');
    }
    if (httpStatusCode != null) {
      if (httpStatusCode < 100 || httpStatusCode > 599) {
        throw RangeError.range(httpStatusCode, 100, 599, 'httpStatusCode');
      }
      final expectedRetryable = isRetryableHttpStatusCode(httpStatusCode);
      if (isRetryable != expectedRetryable) {
        throw ArgumentError(
          'HTTP $httpStatusCode failures must set isRetryable to '
          '$expectedRetryable.',
        );
      }
    }
    return DownloadFailure._(
      code: normalizedCode,
      message: normalizedMessage,
      isRetryable: isRetryable,
      httpStatusCode: httpStatusCode,
    );
  }

  /// Creates a failure from an HTTP response status code.
  factory DownloadFailure.http(int statusCode, {String? message}) {
    if (statusCode < 100 || statusCode > 599) {
      throw RangeError.range(statusCode, 100, 599, 'statusCode');
    }
    final normalizedMessage = message?.trim();
    return DownloadFailure(
      code: 'http_$statusCode',
      message: normalizedMessage == null || normalizedMessage.isEmpty
          ? 'Server responded with HTTP $statusCode.'
          : normalizedMessage,
      isRetryable: isRetryableHttpStatusCode(statusCode),
      httpStatusCode: statusCode,
    );
  }

  /// Creates a transient network failure that may be retried.
  factory DownloadFailure.network({
    String code = 'network_error',
    String message = 'Network transfer failed.',
  }) {
    return DownloadFailure(code: code, message: message, isRetryable: true);
  }

  /// Creates a permanent failure that must not be retried automatically.
  factory DownloadFailure.permanent({
    required String code,
    required String message,
  }) {
    return DownloadFailure(code: code, message: message, isRetryable: false);
  }

  const DownloadFailure._({
    required this.code,
    required this.message,
    required this.isRetryable,
    this.httpStatusCode,
  });

  /// Stable machine-readable failure code.
  final String code;

  /// User-safe failure message.
  final String message;

  /// Whether a retry policy may automatically retry this failure.
  final bool isRetryable;

  /// HTTP status code when the failure came from a server response.
  final int? httpStatusCode;

  /// Whether [statusCode] is considered transient for automatic retries.
  ///
  /// Client errors other than request timeout (408) and rate limiting (429),
  /// and non-transient server errors such as 501 or 505, are permanent.
  static bool isRetryableHttpStatusCode(int statusCode) {
    return statusCode == 408 ||
        statusCode == 429 ||
        statusCode == 500 ||
        statusCode == 502 ||
        statusCode == 503 ||
        statusCode == 504;
  }

  @override
  bool operator ==(Object other) =>
      other is DownloadFailure &&
      other.code == code &&
      other.message == message &&
      other.isRetryable == isRetryable &&
      other.httpStatusCode == httpStatusCode;

  @override
  int get hashCode => Object.hash(code, message, isRetryable, httpStatusCode);

  @override
  String toString() =>
      'DownloadFailure(code: $code, retryable: $isRetryable, '
      'httpStatusCode: $httpStatusCode)';
}
