/// Independent reasons that block writes to the persisted snapshot store.
///
/// Each reason must clear only when its own required fresh evidence is
/// established; resolving one reason never implicitly resolves another.
enum DownloadStoreBlockReason {
  leaseCoordinationUnconfirmed,
  publicationOutcomeIndeterminate,
  corruptOrPartialSnapshot,
  unsupportedFutureSchema,
  ambiguousSnapshotGeneration,
  storageUnreadable,
  repairUnresolved,
}
