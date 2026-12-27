import 'package:downly/features/download_engine/data/persistence/recovery/download_store_block_reason.dart';
import 'package:downly/features/download_engine/data/persistence/recovery/download_store_recovery_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadStoreBlockReason', () {
    test('defines the seven independent block reasons', () {
      expect(DownloadStoreBlockReason.values, [
        DownloadStoreBlockReason.leaseCoordinationUnconfirmed,
        DownloadStoreBlockReason.publicationOutcomeIndeterminate,
        DownloadStoreBlockReason.corruptOrPartialSnapshot,
        DownloadStoreBlockReason.unsupportedFutureSchema,
        DownloadStoreBlockReason.ambiguousSnapshotGeneration,
        DownloadStoreBlockReason.storageUnreadable,
        DownloadStoreBlockReason.repairUnresolved,
      ]);
      expect(DownloadStoreBlockReason.values.map((reason) => reason.name), [
        'leaseCoordinationUnconfirmed',
        'publicationOutcomeIndeterminate',
        'corruptOrPartialSnapshot',
        'unsupportedFutureSchema',
        'ambiguousSnapshotGeneration',
        'storageUnreadable',
        'repairUnresolved',
      ]);
    });
  });

  group('DownloadStoreRecoveryState', () {
    test('defaults to no blocks and no definitive writable classification', () {
      final state = DownloadStoreRecoveryState();

      expect(state.activeBlocks, isEmpty);
      expect(state.hasDefinitiveWritableClassification, isFalse);
      expect(state.isWritable, isFalse);
    });

    test(
      'is writable only when blocks are empty and classification is true',
      () {
        final writable = DownloadStoreRecoveryState(
          hasDefinitiveWritableClassification: true,
        );
        expect(writable.isWritable, isTrue);

        final emptyWithoutClassification = DownloadStoreRecoveryState(
          hasDefinitiveWritableClassification: false,
        );
        expect(emptyWithoutClassification.isWritable, isFalse);

        for (final reason in DownloadStoreBlockReason.values) {
          final blockedWithClassification = DownloadStoreRecoveryState(
            activeBlocks: {reason},
            hasDefinitiveWritableClassification: true,
          );
          expect(blockedWithClassification.activeBlocks, {
            reason,
          }, reason: '${reason.name} must be preserved as an active block');
          expect(
            blockedWithClassification.isWritable,
            isFalse,
            reason: '${reason.name} must block writes even when classified',
          );

          final blockedWithoutClassification = DownloadStoreRecoveryState(
            activeBlocks: {reason},
            hasDefinitiveWritableClassification: false,
          );
          expect(blockedWithoutClassification.isWritable, isFalse);
        }
      },
    );

    test('preserves every block reason independently', () {
      final allBlocks = DownloadStoreRecoveryState(
        activeBlocks: DownloadStoreBlockReason.values.toSet(),
        hasDefinitiveWritableClassification: true,
      );

      expect(
        allBlocks.activeBlocks,
        containsAll(DownloadStoreBlockReason.values),
      );
      expect(
        allBlocks.activeBlocks.length,
        DownloadStoreBlockReason.values.length,
      );
      expect(allBlocks.isWritable, isFalse);

      for (final reason in DownloadStoreBlockReason.values) {
        final onlyReason = DownloadStoreRecoveryState(
          activeBlocks: {reason},
          hasDefinitiveWritableClassification: true,
        );
        final allExceptReason = DownloadStoreRecoveryState(
          activeBlocks: DownloadStoreBlockReason.values
              .where((candidate) => candidate != reason)
              .toSet(),
          hasDefinitiveWritableClassification: true,
        );

        expect(onlyReason, isNot(allExceptReason));
        expect(
          onlyReason.isWritable,
          isFalse,
          reason: '${reason.name} must independently block writes',
        );
        expect(
          allExceptReason.activeBlocks.contains(reason),
          isFalse,
          reason: 'resolving ${reason.name} must not clear other reasons',
        );
        expect(
          allExceptReason.activeBlocks.length,
          DownloadStoreBlockReason.values.length - 1,
        );
      }
    });

    test('defensively copies activeBlocks and exposes an immutable set', () {
      final input = <DownloadStoreBlockReason>{
        DownloadStoreBlockReason.leaseCoordinationUnconfirmed,
        DownloadStoreBlockReason.corruptOrPartialSnapshot,
      };
      final state = DownloadStoreRecoveryState(
        activeBlocks: input,
        hasDefinitiveWritableClassification: true,
      );

      input.clear();
      input.add(DownloadStoreBlockReason.storageUnreadable);

      expect(state.activeBlocks, {
        DownloadStoreBlockReason.leaseCoordinationUnconfirmed,
        DownloadStoreBlockReason.corruptOrPartialSnapshot,
      });
      expect(
        () =>
            state.activeBlocks.add(DownloadStoreBlockReason.storageUnreadable),
        throwsUnsupportedError,
      );
      expect(
        () => state.activeBlocks.remove(
          DownloadStoreBlockReason.leaseCoordinationUnconfirmed,
        ),
        throwsUnsupportedError,
      );
      expect(() => state.activeBlocks.clear(), throwsUnsupportedError);
    });

    test('collapses duplicate block reasons according to Set semantics', () {
      final duplicated = <DownloadStoreBlockReason>{
        DownloadStoreBlockReason.storageUnreadable,
      };
      duplicated.add(DownloadStoreBlockReason.storageUnreadable);
      duplicated.add(DownloadStoreBlockReason.storageUnreadable);

      expect(duplicated.length, 1);

      final state = DownloadStoreRecoveryState(
        activeBlocks: duplicated,
        hasDefinitiveWritableClassification: true,
      );

      expect(state.activeBlocks, {DownloadStoreBlockReason.storageUnreadable});
      expect(state.activeBlocks.length, 1);
      expect(state.isWritable, isFalse);
    });

    test('implements unordered value equality and hashCode', () {
      final first = DownloadStoreRecoveryState(
        activeBlocks: {
          DownloadStoreBlockReason.leaseCoordinationUnconfirmed,
          DownloadStoreBlockReason.repairUnresolved,
        },
        hasDefinitiveWritableClassification: true,
      );
      final same = DownloadStoreRecoveryState(
        activeBlocks: {
          DownloadStoreBlockReason.repairUnresolved,
          DownloadStoreBlockReason.leaseCoordinationUnconfirmed,
        },
        hasDefinitiveWritableClassification: true,
      );

      expect(first, same);
      expect(first.hashCode, same.hashCode);

      final variants = [
        DownloadStoreRecoveryState(
          activeBlocks: {
            DownloadStoreBlockReason.leaseCoordinationUnconfirmed,
            DownloadStoreBlockReason.repairUnresolved,
          },
          hasDefinitiveWritableClassification: false,
        ),
        DownloadStoreRecoveryState(
          activeBlocks: {DownloadStoreBlockReason.leaseCoordinationUnconfirmed},
          hasDefinitiveWritableClassification: true,
        ),
        DownloadStoreRecoveryState(
          activeBlocks: {
            DownloadStoreBlockReason.leaseCoordinationUnconfirmed,
            DownloadStoreBlockReason.repairUnresolved,
            DownloadStoreBlockReason.storageUnreadable,
          },
          hasDefinitiveWritableClassification: true,
        ),
      ];

      for (final variant in variants) {
        expect(first, isNot(variant));
      }
    });
  });
}
