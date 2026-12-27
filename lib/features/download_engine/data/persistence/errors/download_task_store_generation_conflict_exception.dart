/// Thrown when a store mutation's expected generation no longer matches.
class DownloadTaskStoreGenerationConflictException extends StateError {
  DownloadTaskStoreGenerationConflictException()
    : super('Download task store generation conflict.');
}
