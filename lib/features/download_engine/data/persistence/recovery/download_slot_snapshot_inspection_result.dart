import '../contracts/download_storage_slot.dart';
import '../models/download_task_store_snapshot.dart';
import '../models/snapshot_envelope.dart';
import '../serialization/download_snapshot_rejection_reason.dart';

/// Outcome of inspecting one persisted snapshot slot independently.
///
/// This model classifies only the inspected slot. It does not select a slot,
/// compare generations, or decide recovery or writability.
sealed class DownloadSlotSnapshotInspectionResult {
  const DownloadSlotSnapshotInspectionResult({required this.slot});

  /// Slot from which this result was produced.
  final DownloadStorageSlot slot;
}

/// The inspected slot has no stored snapshot content.
final class DownloadSlotSnapshotAbsent
    extends DownloadSlotSnapshotInspectionResult {
  const DownloadSlotSnapshotAbsent({required super.slot});

  @override
  bool operator ==(Object other) =>
      other is DownloadSlotSnapshotAbsent && other.slot == slot;

  @override
  int get hashCode => slot.hashCode;

  @override
  String toString() => 'DownloadSlotSnapshotAbsent(slot: $slot)';
}

/// The inspected slot contained a valid decoded snapshot.
final class DownloadSlotSnapshotValid
    extends DownloadSlotSnapshotInspectionResult {
  const DownloadSlotSnapshotValid({
    required super.slot,
    required this.envelope,
    required this.snapshot,
  });

  /// Validated envelope metadata and canonical payload string.
  final SnapshotEnvelope envelope;

  /// Decoded committed snapshot payload.
  final DownloadTaskStoreSnapshot snapshot;

  @override
  bool operator ==(Object other) =>
      other is DownloadSlotSnapshotValid &&
      other.slot == slot &&
      other.envelope == envelope &&
      other.snapshot == snapshot;

  @override
  int get hashCode => Object.hash(slot, envelope, snapshot);

  @override
  String toString() =>
      'DownloadSlotSnapshotValid(slot: $slot, envelope: $envelope, '
      'snapshot: $snapshot)';
}

/// The inspected slot contains an unsupported future schema version.
final class DownloadSlotSnapshotFutureSchema
    extends DownloadSlotSnapshotInspectionResult {
  const DownloadSlotSnapshotFutureSchema({
    required super.slot,
    required this.reason,
  });

  /// Original serializer rejection reason.
  final DownloadSnapshotRejectionReason reason;

  @override
  bool operator ==(Object other) =>
      other is DownloadSlotSnapshotFutureSchema &&
      other.slot == slot &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(slot, reason);

  @override
  String toString() =>
      'DownloadSlotSnapshotFutureSchema(slot: $slot, reason: $reason)';
}

/// The inspected slot is corrupt or partially written.
final class DownloadSlotSnapshotCorruptOrPartial
    extends DownloadSlotSnapshotInspectionResult {
  const DownloadSlotSnapshotCorruptOrPartial({
    required super.slot,
    required this.reason,
  });

  /// Original serializer rejection reason.
  final DownloadSnapshotRejectionReason reason;

  @override
  bool operator ==(Object other) =>
      other is DownloadSlotSnapshotCorruptOrPartial &&
      other.slot == slot &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(slot, reason);

  @override
  String toString() =>
      'DownloadSlotSnapshotCorruptOrPartial(slot: $slot, reason: $reason)';
}
