import 'package:downly/features/download_engine/data/persistence/contracts/download_storage_slot.dart';
import 'package:downly/features/download_engine/data/persistence/contracts/download_storage_slot_read.dart';
import 'package:downly/features/download_engine/data/persistence/contracts/download_storage_write_result.dart';
import 'package:flutter_test/flutter_test.dart';

String _repeat(String value, int count) => List.filled(count, value).join();

DownloadStorageWriteResult _notApplied({
  String? diagnosticCode,
  String? diagnosticMessage,
}) {
  return DownloadStorageWriteResult.notApplied(
    diagnosticCode: diagnosticCode,
    diagnosticMessage: diagnosticMessage,
  );
}

DownloadStorageWriteResult _indeterminate({
  String? diagnosticCode,
  String? diagnosticMessage,
}) {
  return DownloadStorageWriteResult.indeterminate(
    diagnosticCode: diagnosticCode,
    diagnosticMessage: diagnosticMessage,
  );
}

void main() {
  group('DownloadStorageSlot', () {
    test('defines exactly slots A and B', () {
      expect(DownloadStorageSlot.values, [
        DownloadStorageSlot.a,
        DownloadStorageSlot.b,
      ]);
      expect(DownloadStorageSlot.values.map((slot) => slot.name), ['a', 'b']);
    });
  });

  group('DownloadStorageWriteOutcome', () {
    test('defines exactly the three publication outcomes', () {
      expect(DownloadStorageWriteOutcome.values, [
        DownloadStorageWriteOutcome.committed,
        DownloadStorageWriteOutcome.notApplied,
        DownloadStorageWriteOutcome.indeterminate,
      ]);
      expect(
        DownloadStorageWriteOutcome.values.map((outcome) => outcome.name),
        ['committed', 'notApplied', 'indeterminate'],
      );
    });
  });

  group('DownloadStorageWriteResult', () {
    test('committed carries no diagnostics and has value equality', () {
      final first = DownloadStorageWriteResult.committed();
      final same = DownloadStorageWriteResult.committed();

      expect(first.outcome, DownloadStorageWriteOutcome.committed);
      expect(first.diagnosticCode, isNull);
      expect(first.diagnosticMessage, isNull);
      expect(first, same);
      expect(first.hashCode, same.hashCode);
      expect(first, isNot(DownloadStorageWriteResult.notApplied()));
      expect(first, isNot(DownloadStorageWriteResult.indeterminate()));
    });

    test('notApplied supports optional safe diagnostics', () {
      final bare = DownloadStorageWriteResult.notApplied();
      expect(bare.outcome, DownloadStorageWriteOutcome.notApplied);
      expect(bare.diagnosticCode, isNull);
      expect(bare.diagnosticMessage, isNull);

      final withCode = DownloadStorageWriteResult.notApplied(
        diagnosticCode: 'write_rejected',
      );
      expect(withCode.outcome, DownloadStorageWriteOutcome.notApplied);
      expect(withCode.diagnosticCode, 'write_rejected');
      expect(withCode.diagnosticMessage, isNull);

      final withMessage = DownloadStorageWriteResult.notApplied(
        diagnosticCode: 'write_rejected',
        diagnosticMessage: 'Adapter rejected the write before publication.',
      );
      expect(withMessage.diagnosticCode, 'write_rejected');
      expect(
        withMessage.diagnosticMessage,
        'Adapter rejected the write before publication.',
      );
    });

    test('indeterminate supports optional safe diagnostics', () {
      final bare = DownloadStorageWriteResult.indeterminate();
      expect(bare.outcome, DownloadStorageWriteOutcome.indeterminate);
      expect(bare.diagnosticCode, isNull);
      expect(bare.diagnosticMessage, isNull);

      final withDiagnostics = DownloadStorageWriteResult.indeterminate(
        diagnosticCode: 'write_outcome_unknown',
        diagnosticMessage: 'Adapter could not confirm publication quiescence.',
      );
      expect(
        withDiagnostics.outcome,
        DownloadStorageWriteOutcome.indeterminate,
      );
      expect(withDiagnostics.diagnosticCode, 'write_outcome_unknown');
      expect(
        withDiagnostics.diagnosticMessage,
        'Adapter could not confirm publication quiescence.',
      );
    });

    test(
      'accepts valid diagnostic code boundaries for non-committed results',
      () {
        final factories =
            <
              DownloadStorageWriteResult Function({
                String? diagnosticCode,
                String? diagnosticMessage,
              })
            >[_notApplied, _indeterminate];

        final maxCode = _repeat('a', 64);
        for (final code in ['a', 'write_rejected', 'retry_2', maxCode]) {
          for (final factory in factories) {
            final result = factory(diagnosticCode: code);
            expect(
              result.outcome,
              isNot(DownloadStorageWriteOutcome.committed),
            );
            expect(result.diagnosticCode, code);
          }
        }
      },
    );

    test('rejects invalid diagnostic codes for non-committed results', () {
      final factories =
          <
            DownloadStorageWriteResult Function({
              String? diagnosticCode,
              String? diagnosticMessage,
            })
          >[_notApplied, _indeterminate];
      final invalidCodes = [
        '',
        _repeat('a', 65),
        'WriteRejected',
        'NOT_APPLIED',
        'not-applied',
        'not applied',
        '1write_rejected',
        '_write_rejected',
        'write.rejected',
        'write/rejected',
        'write\nrejected',
        'write_rejected ',
        'é',
      ];

      for (final code in invalidCodes) {
        for (final factory in factories) {
          expect(
            () => factory(diagnosticCode: code),
            throwsArgumentError,
            reason: 'diagnosticCode "$code" must be rejected',
          );
        }
      }
    });

    test('validates diagnostic messages for non-committed results', () {
      final factories =
          <
            DownloadStorageWriteResult Function({
              String? diagnosticCode,
              String? diagnosticMessage,
            })
          >[_notApplied, _indeterminate];

      final maxMessage = _repeat('m', 256);
      final maxLengthResult = _notApplied(
        diagnosticCode: 'safe_code',
        diagnosticMessage: maxMessage,
      );
      expect(maxLengthResult.diagnosticMessage, maxMessage);

      final preservedSpacing = _indeterminate(
        diagnosticCode: 'safe_code',
        diagnosticMessage: '  Retry the write later.  ',
      );
      expect(preservedSpacing.diagnosticMessage, '  Retry the write later.  ');

      for (final factory in factories) {
        expect(
          () => factory(diagnosticMessage: 'Message without code.'),
          throwsArgumentError,
        );
        expect(
          () => factory(diagnosticCode: 'safe_code', diagnosticMessage: ''),
          throwsArgumentError,
        );
        expect(
          () => factory(diagnosticCode: 'safe_code', diagnosticMessage: '   '),
          throwsArgumentError,
        );
        expect(
          () => factory(
            diagnosticCode: 'safe_code',
            diagnosticMessage: 'line\nbreak',
          ),
          throwsArgumentError,
        );
        expect(
          () => factory(
            diagnosticCode: 'safe_code',
            diagnosticMessage: 'carriage\rreturn',
          ),
          throwsArgumentError,
        );
        expect(
          () => factory(
            diagnosticCode: 'safe_code',
            diagnosticMessage: 'null\u0000byte',
          ),
          throwsArgumentError,
        );
        expect(
          () => factory(
            diagnosticCode: 'safe_code',
            diagnosticMessage: 'delete\u007Fbyte',
          ),
          throwsArgumentError,
        );
        expect(
          () => factory(
            diagnosticCode: 'safe_code',
            diagnosticMessage: _repeat('m', 257),
          ),
          throwsArgumentError,
        );
      }
    });

    test(
      'implements value equality and hashCode for outcome and diagnostics',
      () {
        final withDiagnostics = DownloadStorageWriteResult.notApplied(
          diagnosticCode: 'write_rejected',
          diagnosticMessage: 'Adapter rejected the write before publication.',
        );
        final same = DownloadStorageWriteResult.notApplied(
          diagnosticCode: 'write_rejected',
          diagnosticMessage: 'Adapter rejected the write before publication.',
        );

        expect(withDiagnostics, same);
        expect(withDiagnostics.hashCode, same.hashCode);
        expect(DownloadStorageWriteResult.notApplied(), _notApplied());
        expect(
          DownloadStorageWriteResult.indeterminate().hashCode,
          _indeterminate().hashCode,
        );

        expect(
          withDiagnostics,
          isNot(
            DownloadStorageWriteResult.notApplied(
              diagnosticCode: 'write_rejected',
            ),
          ),
        );
        expect(
          withDiagnostics,
          isNot(
            DownloadStorageWriteResult.notApplied(
              diagnosticCode: 'write_rejected',
              diagnosticMessage: 'Different safe message.',
            ),
          ),
        );
        expect(
          withDiagnostics,
          isNot(
            DownloadStorageWriteResult.notApplied(
              diagnosticCode: 'other_code',
              diagnosticMessage:
                  'Adapter rejected the write before publication.',
            ),
          ),
        );
        expect(
          withDiagnostics,
          isNot(
            DownloadStorageWriteResult.indeterminate(
              diagnosticCode: 'write_rejected',
              diagnosticMessage:
                  'Adapter rejected the write before publication.',
            ),
          ),
        );
        expect(
          DownloadStorageWriteResult.indeterminate(
            diagnosticCode: 'write_outcome_unknown',
          ),
          isNot(
            DownloadStorageWriteResult.notApplied(
              diagnosticCode: 'write_outcome_unknown',
            ),
          ),
        );
      },
    );
  });

  group('DownloadStorageSlotRead', () {
    test('represents an absent slot and preserves raw stored content', () {
      const absent = DownloadStorageSlotRead(slot: DownloadStorageSlot.a);
      expect(absent.slot, DownloadStorageSlot.a);
      expect(absent.serializedEnvelope, isNull);

      final rawContent = '  {"not": [valid json\r\n';
      final populated = DownloadStorageSlotRead(
        slot: DownloadStorageSlot.b,
        serializedEnvelope: rawContent,
      );
      expect(populated.slot, DownloadStorageSlot.b);
      expect(populated.serializedEnvelope, rawContent);

      const emptyContent = DownloadStorageSlotRead(
        slot: DownloadStorageSlot.b,
        serializedEnvelope: '',
      );
      expect(emptyContent.serializedEnvelope, '');
    });

    test('implements equality and hashCode for slot and raw content', () {
      const first = DownloadStorageSlotRead(
        slot: DownloadStorageSlot.a,
        serializedEnvelope: 'payload',
      );
      const same = DownloadStorageSlotRead(
        slot: DownloadStorageSlot.a,
        serializedEnvelope: 'payload',
      );

      expect(first, same);
      expect(first.hashCode, same.hashCode);

      final variants = [
        const DownloadStorageSlotRead(
          slot: DownloadStorageSlot.b,
          serializedEnvelope: 'payload',
        ),
        const DownloadStorageSlotRead(
          slot: DownloadStorageSlot.a,
          serializedEnvelope: 'different',
        ),
        const DownloadStorageSlotRead(slot: DownloadStorageSlot.a),
        const DownloadStorageSlotRead(
          slot: DownloadStorageSlot.a,
          serializedEnvelope: '',
        ),
      ];
      for (final variant in variants) {
        expect(first, isNot(variant));
      }
    });

    test('toString does not expose raw serialized content', () {
      const read = DownloadStorageSlotRead(
        slot: DownloadStorageSlot.a,
        serializedEnvelope: '{"payload":"sensitive-test-marker"}',
      );

      expect(read.toString(), isNot(contains('sensitive-test-marker')));
      expect(read.toString(), isNot(contains('payload')));
    });
  });
}
