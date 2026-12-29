part of 'download_store_recovery_decision_resolver.dart';

/// Why a valid inspection was selected as the inspection-derived candidate.
enum DownloadStoreRecoveryCandidateReason {
  /// Exactly one slot contains a valid snapshot; the other is absent.
  soleValidSnapshot,

  /// Both slots contain valid snapshots with different generations.
  higherGeneration,

  /// Both slots contain equal-generation snapshots with equal decoded values.
  ///
  /// Slot A is selected deterministically in this case.
  equalGenerationIdenticalSnapshots,
}

/// Inspection-derived recovery decision for the two snapshot slots.
///
/// This report preserves the original inspection results and expresses only
/// what is established by applying the approved cross-slot policies to those
/// inspections. It does not establish durable commit confirmation, recovery
/// safety, writability, publication outcomes, leases, storage readability, or
/// repair state.
sealed class DownloadStoreRecoveryDecisionReport {
  const DownloadStoreRecoveryDecisionReport({
    required this.slotA,
    required this.slotB,
  });

  /// Original inspection result for Slot A.
  final DownloadSlotSnapshotInspectionResult slotA;

  /// Original inspection result for Slot B.
  final DownloadSlotSnapshotInspectionResult slotB;
}

/// A valid snapshot was selected as the inspection-derived candidate.
///
/// The candidate is not thereby proven durably committed or safe to publish.
final class DownloadStoreRecoveryCandidateDecision
    extends DownloadStoreRecoveryDecisionReport {
  const DownloadStoreRecoveryCandidateDecision._({
    required super.slotA,
    required super.slotB,
    required this.candidate,
    required this.reason,
  });

  /// Exact valid inspection selected from [slotA] or [slotB].
  final DownloadSlotSnapshotValid candidate;

  /// Approved reason the candidate was selected.
  final DownloadStoreRecoveryCandidateReason reason;

  @override
  bool operator ==(Object other) =>
      other is DownloadStoreRecoveryCandidateDecision &&
      other.slotA == slotA &&
      other.slotB == slotB &&
      other.candidate == candidate &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(slotA, slotB, candidate, reason);

  @override
  String toString() =>
      'DownloadStoreRecoveryCandidateDecision(slotA: ${slotA.slot}, '
      'slotB: ${slotB.slot}, candidateSlot: ${candidate.slot}, '
      'reason: $reason)';
}

/// Inspection results require blocking and no candidate is selected.
///
/// [blockReasons] contains only inspection-derived reasons from the approved
/// mapping. It is unmodifiable and non-empty.
final class DownloadStoreRecoveryBlockedDecision
    extends DownloadStoreRecoveryDecisionReport {
  DownloadStoreRecoveryBlockedDecision._({
    required super.slotA,
    required super.slotB,
    required Set<DownloadStoreBlockReason> blockReasons,
  }) : blockReasons = Set<DownloadStoreBlockReason>.unmodifiable(
         Set<DownloadStoreBlockReason>.of(blockReasons),
       );

  /// Distinct inspection-derived reasons blocking candidate selection.
  final Set<DownloadStoreBlockReason> blockReasons;

  @override
  bool operator ==(Object other) =>
      other is DownloadStoreRecoveryBlockedDecision &&
      other.slotA == slotA &&
      other.slotB == slotB &&
      _sameBlockReasons(other.blockReasons, blockReasons);

  @override
  int get hashCode =>
      Object.hash(slotA, slotB, Object.hashAllUnordered(blockReasons));

  @override
  String toString() =>
      'DownloadStoreRecoveryBlockedDecision(slotA: ${slotA.slot}, '
      'slotB: ${slotB.slot}, blockReasons: '
      '{${_formatBlockReasons(blockReasons)}})';
}

/// Both slots are absent, so initialization status is undetermined.
///
/// This report neither treats the empty slots as a legitimate first-run store
/// nor invents a block reason. Trusted initialization evidence must be supplied
/// by a higher-level orchestrator.
final class DownloadStoreRecoveryInitializationUndeterminedDecision
    extends DownloadStoreRecoveryDecisionReport {
  const DownloadStoreRecoveryInitializationUndeterminedDecision._({
    required super.slotA,
    required super.slotB,
  });

  @override
  bool operator ==(Object other) =>
      other is DownloadStoreRecoveryInitializationUndeterminedDecision &&
      other.slotA == slotA &&
      other.slotB == slotB;

  @override
  int get hashCode => Object.hash(slotA, slotB);

  @override
  String toString() =>
      'DownloadStoreRecoveryInitializationUndeterminedDecision('
      'slotA: ${slotA.slot}, slotB: ${slotB.slot})';
}

bool _sameBlockReasons(
  Set<DownloadStoreBlockReason> first,
  Set<DownloadStoreBlockReason> second,
) {
  return first.length == second.length && first.containsAll(second);
}

String _formatBlockReasons(Set<DownloadStoreBlockReason> reasons) {
  final ordered = reasons.toList()
    ..sort((first, second) => first.index.compareTo(second.index));
  return ordered.join(', ');
}
