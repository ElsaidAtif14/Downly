/// Numeric bounds shared by persisted download-engine values.
///
/// The maximum mirrors the largest integer that can be represented exactly by
/// an IEEE-754 double (`Number.MAX_SAFE_INTEGER`). Persisted values must fail
/// closed instead of being silently truncated or normalized.
abstract final class DownloadNumericLimits {
  /// Largest safe integer accepted for persisted engine values.
  static const int maxSafeInteger = 9007199254740991;

  /// Returns [value] when it is an integer from `0` through [maxSafeInteger].
  ///
  /// Throws [RangeError] when [value] is negative or exceeds
  /// [maxSafeInteger].
  static int requireNonNegative(int value, String name) {
    if (value < 0 || value > maxSafeInteger) {
      throw RangeError.range(value, 0, maxSafeInteger, name);
    }
    return value;
  }

  /// Returns [value] when it is an integer from `1` through [maxSafeInteger].
  ///
  /// Throws [RangeError] when [value] is not positive or exceeds
  /// [maxSafeInteger].
  static int requirePositive(int value, String name) {
    if (value < 1 || value > maxSafeInteger) {
      throw RangeError.range(value, 1, maxSafeInteger, name);
    }
    return value;
  }
}
