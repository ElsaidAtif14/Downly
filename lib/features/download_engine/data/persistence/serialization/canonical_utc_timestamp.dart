/// Strict codec for the canonical UTC snapshot timestamp format.
///
/// The canonical format is `YYYY-MM-DDTHH:MM:SS.ffffffZ` with exactly six
/// fractional digits, an uppercase `Z`, and a four-digit year from `0000`
/// through `9999`.
abstract final class CanonicalUtcTimestamp {
  static final RegExp _pattern = RegExp(
    r'^([0-9]{4})-([0-9]{2})-([0-9]{2})T'
    r'([0-9]{2}):([0-9]{2}):([0-9]{2})\.([0-9]{6})Z$',
  );

  /// Formats [value] as `YYYY-MM-DDTHH:MM:SS.ffffffZ`.
  ///
  /// [value] must be in UTC and its year must be within `0000..9999`.
  static String formatUtc(DateTime value) {
    if (!value.isUtc) {
      throw ArgumentError.value(value, 'value', 'must be in UTC');
    }
    final year = value.year;
    if (year < 0 || year > 9999) {
      throw ArgumentError.value(
        value,
        'value',
        'year must be between 0000 and 9999',
      );
    }
    final microsecondText = (value.millisecond * 1000 + value.microsecond)
        .toString()
        .padLeft(6, '0');
    return '${year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}T'
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}:'
        '${value.second.toString().padLeft(2, '0')}'
        '.$microsecondText'
        'Z';
  }

  /// Parses a strict canonical UTC timestamp string.
  ///
  /// Throws [FormatException] for any non-canonical format or invalid calendar
  /// value. Returned [DateTime] values are always in UTC.
  static DateTime parseUtc(String value) {
    final match = _pattern.firstMatch(value);
    if (match == null || match.end != value.length) {
      throw FormatException(
        'Timestamp must match YYYY-MM-DDTHH:MM:SS.ffffffZ.',
        value,
      );
    }

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final hour = int.parse(match.group(4)!);
    final minute = int.parse(match.group(5)!);
    final second = int.parse(match.group(6)!);
    final fraction = match.group(7)!;
    final millisecond = int.parse(fraction.substring(0, 3));
    final microsecond = int.parse(fraction.substring(3));

    if (month < 1 ||
        month > 12 ||
        day < 1 ||
        day > 31 ||
        hour > 23 ||
        minute > 59 ||
        second > 59) {
      throw FormatException(
        'Timestamp contains an invalid date or time.',
        value,
      );
    }

    final parsed = DateTime.utc(
      year,
      month,
      day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );
    if (parsed.year != year ||
        parsed.month != month ||
        parsed.day != day ||
        parsed.hour != hour ||
        parsed.minute != minute ||
        parsed.second != second ||
        parsed.millisecond != millisecond ||
        parsed.microsecond != microsecond) {
      throw FormatException('Timestamp is not a valid calendar date.', value);
    }
    return parsed;
  }
}
