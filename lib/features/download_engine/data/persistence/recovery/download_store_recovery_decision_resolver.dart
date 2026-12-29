library;

import '../contracts/download_storage_slot.dart';
import 'download_slot_snapshot_inspection_result.dart';
import 'download_store_block_reason.dart';

part 'download_store_recovery_decision_report.dart';

/// Resolves two completed slot inspections into an immutable decision report.
///
/// Resolution is synchronous and pure. It performs no storage reads, calls no
/// inspector, and produces only inspection-derived decisions.
abstract final class DownloadStoreRecoveryDecisionResolver {
  static DownloadStoreRecoveryDecisionReport resolve({
    required DownloadSlotSnapshotInspectionResult slotA,
    required DownloadSlotSnapshotInspectionResult slotB,
  }) {
    if (slotA.slot != DownloadStorageSlot.a) {
      throw ArgumentError.value(
        slotA.slot,
        'slotA',
        'must represent DownloadStorageSlot.a',
      );
    }
    if (slotB.slot != DownloadStorageSlot.b) {
      throw ArgumentError.value(
        slotB.slot,
        'slotB',
        'must represent DownloadStorageSlot.b',
      );
    }

    if (slotA is DownloadSlotSnapshotFutureSchema ||
        slotB is DownloadSlotSnapshotFutureSchema ||
        slotA is DownloadSlotSnapshotCorruptOrPartial ||
        slotB is DownloadSlotSnapshotCorruptOrPartial) {
      final blockReasons = <DownloadStoreBlockReason>{};
      if (slotA is DownloadSlotSnapshotFutureSchema ||
          slotB is DownloadSlotSnapshotFutureSchema) {
        blockReasons.add(DownloadStoreBlockReason.unsupportedFutureSchema);
      }
      if (slotA is DownloadSlotSnapshotCorruptOrPartial ||
          slotB is DownloadSlotSnapshotCorruptOrPartial) {
        blockReasons.add(DownloadStoreBlockReason.corruptOrPartialSnapshot);
      }
      return DownloadStoreRecoveryBlockedDecision._(
        slotA: slotA,
        slotB: slotB,
        blockReasons: blockReasons,
      );
    }

    if (slotA is DownloadSlotSnapshotAbsent &&
        slotB is DownloadSlotSnapshotAbsent) {
      return DownloadStoreRecoveryInitializationUndeterminedDecision._(
        slotA: slotA,
        slotB: slotB,
      );
    }

    if (slotA is DownloadSlotSnapshotValid &&
        slotB is DownloadSlotSnapshotValid) {
      final generationA = slotA.snapshot.generation;
      final generationB = slotB.snapshot.generation;
      if (generationA > generationB) {
        return DownloadStoreRecoveryCandidateDecision._(
          slotA: slotA,
          slotB: slotB,
          candidate: slotA,
          reason: DownloadStoreRecoveryCandidateReason.higherGeneration,
        );
      }
      if (generationB > generationA) {
        return DownloadStoreRecoveryCandidateDecision._(
          slotA: slotA,
          slotB: slotB,
          candidate: slotB,
          reason: DownloadStoreRecoveryCandidateReason.higherGeneration,
        );
      }
      if (slotA.snapshot == slotB.snapshot) {
        return DownloadStoreRecoveryCandidateDecision._(
          slotA: slotA,
          slotB: slotB,
          candidate: slotA,
          reason: DownloadStoreRecoveryCandidateReason
              .equalGenerationIdenticalSnapshots,
        );
      }
      return DownloadStoreRecoveryBlockedDecision._(
        slotA: slotA,
        slotB: slotB,
        blockReasons: const <DownloadStoreBlockReason>{
          DownloadStoreBlockReason.ambiguousSnapshotGeneration,
        },
      );
    }

    if (slotA is DownloadSlotSnapshotValid) {
      return DownloadStoreRecoveryCandidateDecision._(
        slotA: slotA,
        slotB: slotB,
        candidate: slotA,
        reason: DownloadStoreRecoveryCandidateReason.soleValidSnapshot,
      );
    }
    if (slotB is DownloadSlotSnapshotValid) {
      return DownloadStoreRecoveryCandidateDecision._(
        slotA: slotA,
        slotB: slotB,
        candidate: slotB,
        reason: DownloadStoreRecoveryCandidateReason.soleValidSnapshot,
      );
    }

    throw StateError(
      'Unreachable slot inspection combination: '
      '${slotA.runtimeType}, ${slotB.runtimeType}',
    );
  }
}
