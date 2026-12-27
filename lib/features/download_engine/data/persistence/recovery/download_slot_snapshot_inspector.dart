import '../contracts/download_state_storage.dart';
import '../contracts/download_storage_slot.dart';
import '../serialization/download_snapshot_deserialization_result.dart';
import '../serialization/download_snapshot_rejection_reason.dart';
import '../serialization/download_snapshot_serializer.dart';
import 'download_slot_snapshot_inspection_result.dart';

/// Inspects one snapshot slot and classifies its current contents.
///
/// Inspection is read-only and per-slot. It does not read another slot, select
/// a recovery candidate, compare generations, or decide writability.
final class DownloadSlotSnapshotInspector {
  DownloadSlotSnapshotInspector(
    this._storage, {
    DownloadSnapshotDeserializationResult Function(String serializedEnvelope)?
    deserializer,
  }) : _deserializer = deserializer ?? DownloadSnapshotSerializer.deserialize;

  final DownloadStateStorage _storage;
  final DownloadSnapshotDeserializationResult Function(
    String serializedEnvelope,
  )
  _deserializer;

  /// Reads and classifies the contents of [slot].
  ///
  /// Storage read failures propagate unchanged. Present non-null content is
  /// passed to the deserializer exactly once.
  Future<DownloadSlotSnapshotInspectionResult> inspect(
    DownloadStorageSlot slot,
  ) async {
    final read = await _storage.readSlot(slot);
    if (read.slot != slot) {
      throw StateError(
        'DownloadStateStorage returned content for slot ${read.slot.name} '
        'while slot ${slot.name} was requested.',
      );
    }

    final serializedEnvelope = read.serializedEnvelope;
    if (serializedEnvelope == null) {
      return DownloadSlotSnapshotAbsent(slot: slot);
    }

    final deserializationResult = _deserializer(serializedEnvelope);
    return switch (deserializationResult) {
      DownloadSnapshotDeserializationSucceeded(
        :final envelope,
        :final snapshot,
      ) =>
        DownloadSlotSnapshotValid(
          slot: slot,
          envelope: envelope,
          snapshot: snapshot,
        ),
      DownloadSnapshotDeserializationRejected(:final reason) =>
        reason == DownloadSnapshotRejectionReason.unsupportedSchemaVersion
            ? DownloadSlotSnapshotFutureSchema(slot: slot, reason: reason)
            : DownloadSlotSnapshotCorruptOrPartial(slot: slot, reason: reason),
    };
  }
}
