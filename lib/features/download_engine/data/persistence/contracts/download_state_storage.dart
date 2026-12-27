import 'download_storage_slot.dart';
import 'download_storage_slot_read.dart';
import 'download_storage_write_result.dart';

/// Raw storage adapter boundary for the two alternating snapshot slots.
///
/// The adapter only reads and writes opaque serialized strings. It must not
/// parse JSON, validate checksums, select generations, classify recovery
/// states, migrate, repair, manage secure URLs, lock, lease, cache, or watch.
abstract interface class DownloadStateStorage {
  /// Reads the raw stored envelope content for [slot].
  ///
  /// Returns a read with a null serialized envelope when the slot is absent.
  /// Stored content is returned unchanged without parsing or validation.
  Future<DownloadStorageSlotRead> readSlot(DownloadStorageSlot slot);

  /// Writes [serializedEnvelope] to the selected [slot].
  ///
  /// The returned Future must not complete until the adapter can guarantee
  /// that no delayed publication from this specific call can occur later. If
  /// the adapter cannot establish that guarantee, it must return
  /// [DownloadStorageWriteResult.indeterminate] rather than
  /// [DownloadStorageWriteOutcome.notApplied].
  ///
  /// [DownloadStorageWriteResult.committed] requires durable confirmation of
  /// the exact requested publication. [DownloadStorageWriteOutcome.notApplied]
  /// requires definitive proof that publication did not occur and cannot
  /// occur later. A failed or timed-out write alone never justifies
  /// [DownloadStorageWriteOutcome.notApplied].
  Future<DownloadStorageWriteResult> writeSlot({
    required DownloadStorageSlot slot,
    required String serializedEnvelope,
  });
}
