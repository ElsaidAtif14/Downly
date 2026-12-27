import 'package:downly/features/download_engine/data/persistence/serialization/canonical_json_writer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CanonicalJsonWriter', () {
    test(
      'sorts object keys deterministically independent of insertion order',
      () {
        final first = <String, Object?>{
          'z': 1,
          'a': <String, Object?>{'y': true, 'b': null},
          'm': <Object?>[3, 2, 1],
        };
        final second = <String, Object?>{
          'm': <Object?>[3, 2, 1],
          'a': <String, Object?>{'b': null, 'y': true},
          'z': 1,
        };

        const expected = '{"a":{"b":null,"y":true},"m":[3,2,1],"z":1}';

        expect(CanonicalJsonWriter.encode(first), expected);
        expect(CanonicalJsonWriter.encode(second), expected);
        expect(
          CanonicalJsonWriter.encode(second),
          CanonicalJsonWriter.encode(first),
        );
      },
    );

    test('sorts keys using String.compareTo', () {
      final value = <String, Object?>{'b': 1, 'a': 3, 'A': 2};

      expect(CanonicalJsonWriter.encode(value), '{"A":2,"a":3,"b":1}');
    });

    test('preserves array order and nested structure', () {
      final value = <Object?>[
        3,
        <String, Object?>{
          'second': <Object?>[true, false, null],
          'first': 'value',
        },
        <Object?>[],
        <String, Object?>{},
      ];

      expect(
        CanonicalJsonWriter.encode(value),
        '[3,{"first":"value","second":[true,false,null]},[],{}]',
      );
    });

    test('encodes top-level scalar values', () {
      expect(CanonicalJsonWriter.encode(null), 'null');
      expect(CanonicalJsonWriter.encode(true), 'true');
      expect(CanonicalJsonWriter.encode(false), 'false');
      expect(CanonicalJsonWriter.encode(0), '0');
      expect(CanonicalJsonWriter.encode(-42), '-42');
      expect(CanonicalJsonWriter.encode(''), '""');
      expect(CanonicalJsonWriter.encode('text'), '"text"');
    });

    test('enforces inclusive safe integer boundaries', () {
      expect(
        CanonicalJsonWriter.encode(-9007199254740991),
        '-9007199254740991',
      );
      expect(CanonicalJsonWriter.encode(9007199254740991), '9007199254740991');
      expect(
        CanonicalJsonWriter.encode(<Object?>[
          -9007199254740991,
          9007199254740991,
        ]),
        '[-9007199254740991,9007199254740991]',
      );

      for (final value in <int>[-9007199254740992, 9007199254740992]) {
        expect(
          () => CanonicalJsonWriter.encode(value),
          throwsArgumentError,
          reason: 'integer $value must be rejected',
        );
      }
      expect(
        () => CanonicalJsonWriter.encode(<Object?>[-9007199254740992]),
        throwsArgumentError,
      );
      expect(
        () => CanonicalJsonWriter.encode(<String, Object?>{
          'value': 9007199254740992,
        }),
        throwsArgumentError,
      );
      expect(
        () => CanonicalJsonWriter.encode(<String, Object?>{
          'nested': <Object?>[
            <String, Object?>{'value': -9007199254740992},
          ],
        }),
        throwsArgumentError,
      );
    });

    test('encodes approved string escapes', () {
      expect(CanonicalJsonWriter.encode('"'), r'"\""');
      expect(CanonicalJsonWriter.encode('\\'), r'"\\"');
      expect(CanonicalJsonWriter.encode('/'), r'"/"');
      expect(CanonicalJsonWriter.encode('\b\t\n\f\r'), r'"\b\t\n\f\r"');
      expect(
        CanonicalJsonWriter.encode('\u0000\u0001\u000b\u001f'),
        r'"\u0000\u0001\u000b\u001f"',
      );
      expect(
        CanonicalJsonWriter.encode(String.fromCharCode(0x7F)),
        '"${String.fromCharCode(0x7F)}"',
      );
    });

    test('escapes map keys and values', () {
      final value = <String, Object?>{
        'quote"': 'back\\slash',
        'line\nbreak': 'tab\tvalue',
      };

      expect(
        CanonicalJsonWriter.encode(value),
        r'{"line\nbreak":"tab\tvalue","quote\"":"back\\slash"}',
      );
    });

    test('emits non-ASCII scalar values directly', () {
      const value = 'café 😀 \u2028';
      final encoded = CanonicalJsonWriter.encode(value);

      expect(encoded, '"café 😀 \u2028"');
      expect(encoded.contains(r'\u'), isFalse);
    });

    test('emits no whitespace, trailing newline, or BOM', () {
      final encoded = CanonicalJsonWriter.encode(<String, Object?>{
        'b': <String, Object?>{'y': 2, 'x': 1},
        'a': 'value',
      });

      expect(encoded, '{"a":"value","b":{"x":1,"y":2}}');
      expect(encoded.endsWith('\n'), isFalse);
      expect(encoded.contains(' '), isFalse);
      expect(encoded.codeUnitAt(0), isNot(0xFEFF));
    });

    test('rejects unpaired UTF-16 surrogate code units', () {
      final highOnly = String.fromCharCode(0xD800);
      final lowOnly = String.fromCharCode(0xDC00);
      final highThenAscii = String.fromCharCodes(<int>[0xD800, 0x0041]);
      final lowThenHigh = String.fromCharCodes(<int>[0xDC00, 0xD800]);

      for (final value in <String>[
        highOnly,
        lowOnly,
        highThenAscii,
        lowThenHigh,
      ]) {
        expect(
          () => CanonicalJsonWriter.encode(value),
          throwsFormatException,
          reason: 'value must be rejected',
        );
      }
      expect(
        () => CanonicalJsonWriter.encode(<String, Object?>{highOnly: 1}),
        throwsFormatException,
      );
      expect(
        () => CanonicalJsonWriter.encode(<Object?>[
          <String, Object?>{'nested': lowOnly},
        ]),
        throwsFormatException,
      );
    });

    test('accepts valid surrogate pairs', () {
      final value = String.fromCharCodes(<int>[0xD83D, 0xDE00]);

      expect(CanonicalJsonWriter.encode(value), '"😀"');
    });

    test('rejects non-string map keys', () {
      expect(
        () => CanonicalJsonWriter.encode(<Object?, Object?>{1: 'value'}),
        throwsArgumentError,
      );
      expect(
        () => CanonicalJsonWriter.encode(<Object?, Object?>{null: 'value'}),
        throwsArgumentError,
      );
      expect(
        () => CanonicalJsonWriter.encode(<Object?, Object?>{
          <String, Object?>{
            'nested': <Object?, Object?>{2: 'value'},
          }: 'outer',
        }),
        throwsArgumentError,
      );
    });

    test('rejects floating-point and unsupported values', () {
      final unsupported = <Object?>[
        1.0,
        -0.0,
        1.5,
        double.nan,
        double.infinity,
        double.negativeInfinity,
        DateTime.utc(2026),
        <int>{1, 2},
        Object(),
        const Symbol('value'),
      ];

      for (final value in unsupported) {
        expect(
          () => CanonicalJsonWriter.encode(value),
          throwsArgumentError,
          reason: 'unsupported value $value must be rejected',
        );
      }
      expect(
        () => CanonicalJsonWriter.encode(<Object?>[
          <String, Object?>{'nested': 1.0},
        ]),
        throwsArgumentError,
      );
    });

    test('rejects direct cyclic lists and maps', () {
      final list = <Object?>[];
      list.add(list);

      expect(() => CanonicalJsonWriter.encode(list), throwsArgumentError);
      expect(list, hasLength(1));
      expect(list.single, same(list));

      final map = <String, Object?>{};
      map['self'] = map;

      expect(() => CanonicalJsonWriter.encode(map), throwsArgumentError);
      expect(map, hasLength(1));
      expect(map['self'], same(map));
    });

    test('rejects indirect cycles involving lists and maps', () {
      final list = <Object?>[];
      final map = <String, Object?>{'list': list};
      list.add(map);

      expect(() => CanonicalJsonWriter.encode(list), throwsArgumentError);
      expect(() => CanonicalJsonWriter.encode(map), throwsArgumentError);

      final firstList = <Object?>[];
      final secondList = <Object?>[firstList];
      firstList.add(secondList);

      expect(() => CanonicalJsonWriter.encode(firstList), throwsArgumentError);
      expect(() => CanonicalJsonWriter.encode(secondList), throwsArgumentError);
    });

    test('allows repeated references to the same acyclic container', () {
      final sharedList = <Object?>[1, 2];
      final sharedMap = <String, Object?>{'items': sharedList};
      final input = <String, Object?>{
        'first': sharedMap,
        'list': <Object?>[sharedList, sharedMap, sharedList],
        'second': sharedMap,
      };

      expect(
        CanonicalJsonWriter.encode(input),
        '{"first":{"items":[1,2]},'
        '"list":[[1,2],{"items":[1,2]},[1,2]],'
        '"second":{"items":[1,2]}}',
      );
    });

    test('does not mutate input collections', () {
      final sharedList = <Object?>[1, 2];
      final sharedMap = <String, Object?>{'items': sharedList};
      final input = <Object?>[sharedMap, sharedList];

      expect(CanonicalJsonWriter.encode(input), '[{"items":[1,2]},[1,2]]');
      expect(input, hasLength(2));
      expect(input[0], same(sharedMap));
      expect(input[1], same(sharedList));
      expect(sharedMap, hasLength(1));
      expect(sharedMap['items'], same(sharedList));
      expect(sharedList, <Object?>[1, 2]);
    });
  });
}
