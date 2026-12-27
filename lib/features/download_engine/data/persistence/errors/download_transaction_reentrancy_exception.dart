/// Thrown when a transaction operation is re-entered unsafely.
class DownloadTransactionReentrancyException extends StateError {
  DownloadTransactionReentrancyException()
    : super('Reentrant download transaction operation is not allowed.');
}
