import '../contracts/download_transaction_state.dart';

/// Thrown when a transaction operation is attempted after closure.
class DownloadTransactionClosedException extends StateError {
  DownloadTransactionClosedException({this.state})
    : super(
        state == null
            ? 'Download transaction is closed.'
            : 'Download transaction is closed (${state.name}).',
      ) {
    if (state == DownloadTransactionState.open) {
      throw ArgumentError.value(
        state,
        'state',
        'must be a terminal transaction state, not open',
      );
    }
  }

  /// Terminal transaction state observed when the operation was rejected.
  final DownloadTransactionState? state;
}
