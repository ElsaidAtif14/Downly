/// Thrown when a transaction callback succeeds without requesting commit.
class DownloadTransactionNotCommittedException extends StateError {
  DownloadTransactionNotCommittedException()
    : super('Download transaction completed without requesting commit.');
}
