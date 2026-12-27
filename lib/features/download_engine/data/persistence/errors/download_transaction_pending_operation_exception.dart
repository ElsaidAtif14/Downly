/// Thrown when commit is requested while secure URL writes remain pending.
class DownloadTransactionPendingOperationException extends StateError {
  DownloadTransactionPendingOperationException()
    : super('Cannot commit while secure URL operations are still pending.');
}
