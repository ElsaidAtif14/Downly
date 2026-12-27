/// Thrown when a mutation is attempted after commit intent was requested.
class DownloadTransactionCommitRequestedException extends StateError {
  DownloadTransactionCommitRequestedException()
    : super(
        'Download transaction candidate is sealed after commit was requested.',
      );
}
