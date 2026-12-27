/// Reason a snapshot serialization or deserialization request was rejected.
enum DownloadSnapshotRejectionReason {
  unrepresentableSnapshot,
  invalidWrittenAt,
  malformedEnvelope,
  unsupportedSchemaVersion,
  checksumMismatch,
  invalidPayload,
  generationMismatch,
}
