import 'package:downly/features/download_engine/data/persistence/contracts/download_state_transaction.dart';
import 'package:downly/features/download_engine/data/persistence/contracts/download_task_store.dart';
import 'package:downly/features/download_engine/data/persistence/contracts/download_transaction_state.dart';
import 'package:downly/features/download_engine/data/persistence/errors/download_task_store_generation_conflict_exception.dart';
import 'package:downly/features/download_engine/data/persistence/errors/download_transaction_closed_exception.dart';
import 'package:downly/features/download_engine/data/persistence/errors/download_transaction_commit_requested_exception.dart';
import 'package:downly/features/download_engine/data/persistence/errors/download_transaction_not_committed_exception.dart';
import 'package:downly/features/download_engine/data/persistence/errors/download_transaction_pending_operation_exception.dart';
import 'package:downly/features/download_engine/data/persistence/errors/download_transaction_reentrancy_exception.dart';
import 'package:flutter_test/flutter_test.dart';

int _syncTransactionCallback(DownloadStateTransaction transaction) => 42;

Future<String> _asyncTransactionCallback(
  DownloadStateTransaction transaction,
) async {
  return 'result';
}

void main() {
  group('DownloadTransactionState', () {
    test('defines exactly the four lifecycle states', () {
      expect(DownloadTransactionState.values, [
        DownloadTransactionState.open,
        DownloadTransactionState.committed,
        DownloadTransactionState.aborted,
        DownloadTransactionState.indeterminate,
      ]);
      expect(DownloadTransactionState.values.map((state) => state.name), [
        'open',
        'committed',
        'aborted',
        'indeterminate',
      ]);
    });
  });

  group('DownloadStateTransactionCallback', () {
    test('accepts synchronous and asynchronous callbacks', () {
      final DownloadStateTransactionCallback<int> syncCallback =
          _syncTransactionCallback;
      final DownloadStateTransactionCallback<String> asyncCallback =
          _asyncTransactionCallback;

      expect(syncCallback, same(_syncTransactionCallback));
      expect(asyncCallback, same(_asyncTransactionCallback));
      expect(syncCallback, isA<DownloadStateTransactionCallback<int>>());
      expect(asyncCallback, isA<DownloadStateTransactionCallback<String>>());
    });
  });

  group('DownloadStateTransaction exceptions', () {
    test(
      'closed exception extends StateError and preserves optional state',
      () {
        final closed = DownloadTransactionClosedException();
        expect(closed, isA<StateError>());
        expect(closed.state, isNull);
        expect(closed.message, 'Download transaction is closed.');
        expect(closed.toString(), 'Bad state: Download transaction is closed.');

        for (final state in [
          DownloadTransactionState.committed,
          DownloadTransactionState.aborted,
          DownloadTransactionState.indeterminate,
        ]) {
          final withState = DownloadTransactionClosedException(state: state);
          expect(withState, isA<StateError>());
          expect(withState.state, state);
          expect(
            withState.message,
            'Download transaction is closed (${state.name}).',
          );
          expect(withState.toString(), contains(state.name));
        }

        expect(
          () => DownloadTransactionClosedException(
            state: DownloadTransactionState.open,
          ),
          throwsArgumentError,
        );
      },
    );

    test('generation conflict exception is a safe StateError', () {
      final exception = DownloadTaskStoreGenerationConflictException();

      expect(exception, isA<StateError>());
      expect(exception.message, 'Download task store generation conflict.');
      expect(exception.toString(), contains(exception.message));
    });

    test('pending operation exception is a safe StateError', () {
      final exception = DownloadTransactionPendingOperationException();

      expect(exception, isA<StateError>());
      expect(
        exception.message,
        'Cannot commit while secure URL operations are still pending.',
      );
      expect(exception.toString(), contains(exception.message));
    });

    test('commit requested exception is a safe StateError', () {
      final exception = DownloadTransactionCommitRequestedException();

      expect(exception, isA<StateError>());
      expect(
        exception.message,
        'Download transaction candidate is sealed after commit was requested.',
      );
      expect(exception.toString(), contains(exception.message));
    });

    test('not committed exception is a safe StateError', () {
      final exception = DownloadTransactionNotCommittedException();

      expect(exception, isA<StateError>());
      expect(
        exception.message,
        'Download transaction completed without requesting commit.',
      );
      expect(exception.toString(), contains(exception.message));
    });

    test('reentrancy exception is a safe StateError', () {
      final exception = DownloadTransactionReentrancyException();

      expect(exception, isA<StateError>());
      expect(
        exception.message,
        'Reentrant download transaction operation is not allowed.',
      );
      expect(exception.toString(), contains(exception.message));
    });

    test('exception messages expose no source URLs or sensitive details', () {
      final exceptions = <StateError>[
        DownloadTransactionClosedException(),
        DownloadTransactionClosedException(
          state: DownloadTransactionState.committed,
        ),
        DownloadTaskStoreGenerationConflictException(),
        DownloadTransactionPendingOperationException(),
        DownloadTransactionCommitRequestedException(),
        DownloadTransactionNotCommittedException(),
        DownloadTransactionReentrancyException(),
      ];
      const forbiddenFragments = [
        'http://',
        'https://',
        'file://',
        'token',
        'password',
        'credential',
        'secret',
        'bearer',
        '/home/',
        '/storage/',
      ];

      for (final exception in exceptions) {
        final text = exception.toString().toLowerCase();
        for (final fragment in forbiddenFragments) {
          expect(
            text,
            isNot(contains(fragment)),
            reason: '${exception.runtimeType} exposed "$fragment"',
          );
        }
      }
    });
  });
}
