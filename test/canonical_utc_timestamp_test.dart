import 'package:downly/features/download_engine/data/persistence/serialization/canonical_utc_timestamp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CanonicalUtcTimestamp.formatUtc', () {
    test('formats exactly six fractional digits', () {
      expect(
        CanonicalUtcTimestamp.formatUtc(DateTime.utc(2026, 1, 2, 3, 4, 5)),
        '2026-01-02T03:04:05.000000Z',
      );
      expect(
        CanonicalUtcTimestamp.formatUtc(
          DateTime.utc(2026, 1, 2, 3, 4, 5, 0, 1),
        ),
        '2026-01-02T03:04:05.000001Z',
      );
      expect(
        CanonicalUtcTimestamp.formatUtc(
          DateTime.utc(2026, 1, 2, 3, 4, 5, 6, 7),
        ),
        '2026-01-02T03:04:05.006007Z',
      );
      expect(
        CanonicalUtcTimestamp.formatUtc(
          DateTime.utc(2026, 1, 2, 3, 4, 5, 123, 456),
        ),
        '2026-01-02T03:04:05.123456Z',
      );
      expect(
        CanonicalUtcTimestamp.formatUtc(
          DateTime.utc(2026, 1, 2, 3, 4, 5, 999, 999),
        ),
        '2026-01-02T03:04:05.999999Z',
      );
    });

    test('formats zero microseconds with all six digits', () {
      expect(
        CanonicalUtcTimestamp.formatUtc(DateTime.utc(2026, 12, 31, 23, 59, 59)),
        '2026-12-31T23:59:59.000000Z',
      );
    });

    test('formats year 0000 and 9999 boundaries', () {
      final minimum = DateTime.utc(0, 1, 1);
      final maximum = DateTime.utc(9999, 12, 31, 23, 59, 59, 999, 999);

      expect(minimum.year, 0);
      expect(
        CanonicalUtcTimestamp.formatUtc(minimum),
        '0000-01-01T00:00:00.000000Z',
      );
      expect(maximum.year, 9999);
      expect(
        CanonicalUtcTimestamp.formatUtc(maximum),
        '9999-12-31T23:59:59.999999Z',
      );
    });

    test('rejects non-UTC input', () {
      expect(
        () => CanonicalUtcTimestamp.formatUtc(DateTime(2026, 1, 1)),
        throwsArgumentError,
      );
      expect(
        () => CanonicalUtcTimestamp.formatUtc(DateTime.utc(2026).toLocal()),
        throwsArgumentError,
      );
    });

    test('rejects years outside 0000 through 9999', () {
      expect(
        () => CanonicalUtcTimestamp.formatUtc(DateTime.utc(-1, 12, 31)),
        throwsArgumentError,
      );
      expect(
        () => CanonicalUtcTimestamp.formatUtc(DateTime.utc(10000, 1, 1)),
        throwsArgumentError,
      );
    });
  });

  group('CanonicalUtcTimestamp.parseUtc', () {
    test('parses exact six-digit timestamps as UTC', () {
      final parsed = CanonicalUtcTimestamp.parseUtc(
        '2026-01-02T03:04:05.123456Z',
      );

      expect(parsed.isUtc, isTrue);
      expect(parsed.year, 2026);
      expect(parsed.month, 1);
      expect(parsed.day, 2);
      expect(parsed.hour, 3);
      expect(parsed.minute, 4);
      expect(parsed.second, 5);
      expect(parsed.millisecond, 123);
      expect(parsed.microsecond, 456);
      expect(
        parsed.microsecondsSinceEpoch,
        DateTime.utc(2026, 1, 2, 3, 4, 5, 123, 456).microsecondsSinceEpoch,
      );
    });

    test('preserves one microsecond and zero fraction', () {
      final oneMicrosecond = CanonicalUtcTimestamp.parseUtc(
        '2026-01-01T00:00:00.000001Z',
      );
      final zeroFraction = CanonicalUtcTimestamp.parseUtc(
        '2026-01-01T00:00:00.000000Z',
      );

      expect(oneMicrosecond.millisecond, 0);
      expect(oneMicrosecond.microsecond, 1);
      expect(zeroFraction.millisecond, 0);
      expect(zeroFraction.microsecond, 0);
    });

    test('accepts valid leap-year dates', () {
      expect(
        CanonicalUtcTimestamp.parseUtc('2024-02-29T12:34:56.789012Z'),
        DateTime.utc(2024, 2, 29, 12, 34, 56, 789, 12),
      );
      expect(
        CanonicalUtcTimestamp.parseUtc('2000-02-29T00:00:00.000000Z'),
        DateTime.utc(2000, 2, 29),
      );
    });

    test('rejects invalid calendar dates instead of normalizing them', () {
      const invalidDates = <String>[
        '2026-02-30T00:00:00.000000Z',
        '2026-02-29T00:00:00.000000Z',
        '1900-02-29T00:00:00.000000Z',
        '2024-04-31T00:00:00.000000Z',
        '2026-00-01T00:00:00.000000Z',
        '2026-13-01T00:00:00.000000Z',
        '2026-01-00T00:00:00.000000Z',
        '2026-01-32T00:00:00.000000Z',
        '2026-01-01T24:00:00.000000Z',
        '2026-01-01T00:60:00.000000Z',
        '2026-01-01T00:00:60.000000Z',
      ];

      for (final value in invalidDates) {
        expect(
          () => CanonicalUtcTimestamp.parseUtc(value),
          throwsFormatException,
          reason: 'invalid timestamp $value must be rejected',
        );
      }
    });

    test('rejects non-canonical timestamp strings', () {
      const invalidFormats = <String>[
        '2026-01-01T00:00:00.000000z',
        '2026-01-01t00:00:00.000000Z',
        '2026-01-01T00:00:00.000000+00:00',
        '2026-01-01T00:00:00.000000+0000',
        '2026-01-01T00:00:00Z',
        '2026-01-01T00:00:00.123Z',
        '2026-01-01T00:00:00.1234567Z',
        '2026-01-01T00:00:00Z\n',
        '2026-01-01T00:00:00.000000Z\n',
        ' 2026-01-01T00:00:00.000000Z',
        '2026-01-01T00:00:00.000000Z ',
        '2026-1-01T00:00:00.000000Z',
        '2026-01-1T00:00:00.000000Z',
        '2026-01-01 00:00:00.000000Z',
        '2026-01-01T00:00:00,000000Z',
        '',
      ];

      for (final value in invalidFormats) {
        expect(
          () => CanonicalUtcTimestamp.parseUtc(value),
          throwsFormatException,
          reason: 'non-canonical timestamp "$value" must be rejected',
        );
      }
    });

    test('round-trips values while preserving microseconds', () {
      final values = <DateTime>[
        DateTime.utc(2026, 1, 1),
        DateTime.utc(2026, 1, 1, 0, 0, 0, 0, 1),
        DateTime.utc(2026, 1, 1, 0, 0, 0, 1, 0),
        DateTime.utc(2026, 1, 1, 0, 0, 0, 123, 456),
        DateTime.utc(2026, 1, 1, 0, 0, 0, 999, 999),
        DateTime.utc(2024, 2, 29, 23, 59, 59, 999, 999),
        DateTime.utc(0, 1, 1),
        DateTime.utc(9999, 12, 31, 23, 59, 59, 999, 999),
      ];

      for (final value in values) {
        final formatted = CanonicalUtcTimestamp.formatUtc(value);
        final parsed = CanonicalUtcTimestamp.parseUtc(formatted);

        expect(parsed.isUtc, isTrue);
        expect(parsed, value);
        expect(parsed.microsecondsSinceEpoch, value.microsecondsSinceEpoch);
        expect(CanonicalUtcTimestamp.formatUtc(parsed), formatted);
      }
    });
  });
}
