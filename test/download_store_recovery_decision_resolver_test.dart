import 'package:downly/features/download_engine/data/persistence/contracts/download_storage_slot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_engine_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_store_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/snapshot_envelope.dart';
import 'package:downly/features/download_engine/data/persistence/recovery/download_slot_snapshot_inspection_result.dart';
import 'package:downly/features/download_engine/data/persistence/recovery/download_store_block_reason.dart';
import 'package:downly/features/download_engine/data/persistence/recovery/download_store_recovery_decision_resolver.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_checksum.dart';
import 'package:downly/features/download_engine/data/persistence/serialization/download_snapshot_rejection_reason.dart';
import 'package:downly/features/download_engine/domain/entities/download_queue_state.dart';
import 'package:flutter_test/flutter_test.dart';

final _writtenAt = DateTime.utc(2026, 1, 2, 3, 4, 5, 123, 456);
final _laterWrittenAt = DateTime.utc(2026, 1, 3, 3, 4, 5, 123, 456);
final _queueUpdatedAt = DateTime.utc(2026, 1, 1);

DownloadTaskStoreSnapshot _snapshot({
  int generation = 0,
  int queueRevision = 0,
}) {
  return DownloadTaskStoreSnapshot(
    generation: generation,
    engineSnapshot: DownloadEngineSnapshot(
      records: const [],
      queueState: DownloadQueueState(
        revision: queueRevision,
        updatedAt: _queueUpdatedAt,
      ),
    ),
  );
}

DownloadSlotSnapshotValid _valid(
  DownloadStorageSlot slot, {
  int generation = 0,
  int queueRevision = 0,
  DateTime? writtenAt,
  String? payload,
}) {
  final canonicalPayload = payload ?? '{"generation":$generation}';
  return DownloadSlotSnapshotValid(
    slot: slot,
    envelope: SnapshotEnvelope(
      schemaVersion: 1,
      generation: generation,
      writtenAt: writtenAt ?? _writtenAt,
      checksumSha256: DownloadSnapshotChecksum.compute(canonicalPayload),
      canonicalPayloadJson: canonicalPayload,
    ),
    snapshot: _snapshot(generation: generation, queueRevision: queueRevision),
  );
}

DownloadSlotSnapshotAbsent _absent(DownloadStorageSlot slot) {
  return DownloadSlotSnapshotAbsent(slot: slot);
}

DownloadSlotSnapshotFutureSchema _future(DownloadStorageSlot slot) {
  return DownloadSlotSnapshotFutureSchema(
    slot: slot,
    reason: DownloadSnapshotRejectionReason.unsupportedSchemaVersion,
  );
}

DownloadSlotSnapshotCorruptOrPartial _corrupt(DownloadStorageSlot slot) {
  return DownloadSlotSnapshotCorruptOrPartial(
    slot: slot,
    reason: DownloadSnapshotRejectionReason.checksumMismatch,
  );
}

DownloadStoreRecoveryDecisionReport _resolve(
  DownloadSlotSnapshotInspectionResult slotA,
  DownloadSlotSnapshotInspectionResult slotB,
) {
  return DownloadStoreRecoveryDecisionResolver.resolve(
    slotA: slotA,
    slotB: slotB,
  );
}

DownloadStoreRecoveryCandidateDecision _expectCandidate(
  DownloadStoreRecoveryDecisionReport report, {
  required DownloadSlotSnapshotInspectionResult slotA,
  required DownloadSlotSnapshotInspectionResult slotB,
  required DownloadStorageSlot candidateSlot,
  required DownloadStoreRecoveryCandidateReason reason,
  required DownloadSlotSnapshotInspectionResult expectedCandidate,
}) {
  final candidateReport = report as DownloadStoreRecoveryCandidateDecision;
  expect(candidateReport.slotA, same(slotA));
  expect(candidateReport.slotB, same(slotB));
  expect(candidateReport.candidate, same(expectedCandidate));
  expect(candidateReport.candidate.slot, candidateSlot);
  expect(candidateReport.reason, reason);
  return candidateReport;
}

DownloadStoreRecoveryBlockedDecision _expectBlocked(
  DownloadStoreRecoveryDecisionReport report, {
  required DownloadSlotSnapshotInspectionResult slotA,
  required DownloadSlotSnapshotInspectionResult slotB,
  required Set<DownloadStoreBlockReason> expectedReasons,
}) {
  final blockedReport = report as DownloadStoreRecoveryBlockedDecision;
  expect(blockedReport.slotA, same(slotA));
  expect(blockedReport.slotB, same(slotB));
  expect(blockedReport.blockReasons, expectedReasons);
  return blockedReport;
}

DownloadStoreRecoveryInitializationUndeterminedDecision
_expectInitializationUndetermined(
  DownloadStoreRecoveryDecisionReport report, {
  required DownloadSlotSnapshotInspectionResult slotA,
  required DownloadSlotSnapshotInspectionResult slotB,
}) {
  final initializationReport =
      report as DownloadStoreRecoveryInitializationUndeterminedDecision;
  expect(initializationReport.slotA, same(slotA));
  expect(initializationReport.slotB, same(slotB));
  return initializationReport;
}

void main() {
  group('DownloadStoreRecoveryDecisionReport', () {
    test(
      'candidate decision preserves inputs and exact candidate identity',
      () {
        final slotA = _valid(DownloadStorageSlot.a, generation: 2);
        final slotB = _absent(DownloadStorageSlot.b);

        final report = _resolve(slotA, slotB);

        final candidateReport = _expectCandidate(
          report,
          slotA: slotA,
          slotB: slotB,
          candidateSlot: DownloadStorageSlot.a,
          reason: DownloadStoreRecoveryCandidateReason.soleValidSnapshot,
          expectedCandidate: slotA,
        );
        expect(candidateReport.candidate, same(slotA));
      },
    );

    test('candidate decision accepts Slot B as the exact candidate', () {
      final slotA = _absent(DownloadStorageSlot.a);
      final slotB = _valid(DownloadStorageSlot.b);

      final report = _resolve(slotA, slotB);

      final candidateReport = _expectCandidate(
        report,
        slotA: slotA,
        slotB: slotB,
        candidateSlot: DownloadStorageSlot.b,
        reason: DownloadStoreRecoveryCandidateReason.soleValidSnapshot,
        expectedCandidate: slotB,
      );
      expect(candidateReport.candidate, same(slotB));
    });

    test(
      'blocked decision exposes unmodifiable inspection-derived reasons',
      () {
        final slotA = _corrupt(DownloadStorageSlot.a);
        final slotB = _future(DownloadStorageSlot.b);

        final report = _resolve(slotA, slotB);

        final blockedReport = _expectBlocked(
          report,
          slotA: slotA,
          slotB: slotB,
          expectedReasons: {
            DownloadStoreBlockReason.unsupportedFutureSchema,
            DownloadStoreBlockReason.corruptOrPartialSnapshot,
          },
        );
        expect(
          () => blockedReport.blockReasons.add(
            DownloadStoreBlockReason.ambiguousSnapshotGeneration,
          ),
          throwsUnsupportedError,
        );
      },
    );

    test('initialization-undetermined decision preserves absent inputs and '
        'requires both slots absent', () {
      final absentA = _absent(DownloadStorageSlot.a);
      final absentB = _absent(DownloadStorageSlot.b);
      final report = _resolve(absentA, absentB);
      _expectInitializationUndetermined(report, slotA: absentA, slotB: absentB);

      final validA = _valid(DownloadStorageSlot.a);
      final candidate = _resolve(validA, absentB);
      expect(candidate, isA<DownloadStoreRecoveryCandidateDecision>());
      expect(
        candidate,
        isNot(isA<DownloadStoreRecoveryInitializationUndeterminedDecision>()),
      );

      final futureB = _future(DownloadStorageSlot.b);
      final blocked = _resolve(absentA, futureB);
      expect(blocked, isA<DownloadStoreRecoveryBlockedDecision>());
      expect(
        blocked,
        isNot(isA<DownloadStoreRecoveryInitializationUndeterminedDecision>()),
      );
    });

    test('candidate decisions implement value equality and hashCode', () {
      final first = _resolve(
        _valid(DownloadStorageSlot.a, generation: 2),
        _absent(DownloadStorageSlot.b),
      );
      final same = _resolve(
        _valid(DownloadStorageSlot.a, generation: 2),
        _absent(DownloadStorageSlot.b),
      );

      expect(first, same);
      expect(first.hashCode, same.hashCode);

      final differentReason = _resolve(
        _valid(DownloadStorageSlot.a, generation: 2),
        _valid(DownloadStorageSlot.b, generation: 1),
      );
      expect(differentReason, isA<DownloadStoreRecoveryCandidateDecision>());
      expect(first, isNot(differentReason));
    });

    test(
      'candidate decisions with semantically different inputs are unequal',
      () {
        final first = _resolve(
          _valid(DownloadStorageSlot.a, generation: 2, queueRevision: 1),
          _absent(DownloadStorageSlot.b),
        );
        final differentSnapshot = _resolve(
          _valid(DownloadStorageSlot.a, generation: 2, queueRevision: 2),
          _absent(DownloadStorageSlot.b),
        );

        expect(first, isA<DownloadStoreRecoveryCandidateDecision>());
        expect(
          differentSnapshot,
          isA<DownloadStoreRecoveryCandidateDecision>(),
        );
        expect(first, isNot(differentSnapshot));
      },
    );

    test('blocked equality and hashCode are stable for equal inputs', () {
      final slotA = _future(DownloadStorageSlot.a);
      final slotB = _corrupt(DownloadStorageSlot.b);
      final first = _resolve(slotA, slotB);
      final same = _resolve(
        _future(DownloadStorageSlot.a),
        _corrupt(DownloadStorageSlot.b),
      );

      expect(first, isA<DownloadStoreRecoveryBlockedDecision>());
      expect(first, same);
      expect(first.hashCode, same.hashCode);
    });

    test('blocked decisions with different inspected inputs are unequal', () {
      final first = _resolve(
        _valid(DownloadStorageSlot.a, generation: 5, queueRevision: 1),
        _valid(DownloadStorageSlot.b, generation: 5, queueRevision: 2),
      );
      final differentInputs = _resolve(
        _valid(DownloadStorageSlot.a, generation: 5, queueRevision: 1),
        _valid(DownloadStorageSlot.b, generation: 5, queueRevision: 3),
      );

      expect(first, isA<DownloadStoreRecoveryBlockedDecision>());
      expect(differentInputs, isA<DownloadStoreRecoveryBlockedDecision>());
      expect(first, isNot(differentInputs));
    });

    test('decision variants are unequal across concrete report types', () {
      final candidate = _resolve(
        _valid(DownloadStorageSlot.a),
        _absent(DownloadStorageSlot.b),
      );
      final blocked = _resolve(
        _absent(DownloadStorageSlot.a),
        _future(DownloadStorageSlot.b),
      );
      final initialization = _resolve(
        _absent(DownloadStorageSlot.a),
        _absent(DownloadStorageSlot.b),
      );

      expect(candidate, isNot(blocked));
      expect(candidate, isNot(initialization));
      expect(blocked, isNot(initialization));
    });

    test('initialization-undetermined decisions support equality', () {
      final first = _resolve(
        _absent(DownloadStorageSlot.a),
        _absent(DownloadStorageSlot.b),
      );
      final same = _resolve(
        _absent(DownloadStorageSlot.a),
        _absent(DownloadStorageSlot.b),
      );

      expect(
        first,
        isA<DownloadStoreRecoveryInitializationUndeterminedDecision>(),
      );
      expect(first, same);
      expect(first.hashCode, same.hashCode);
    });

    test('toString output is safe for every decision variant', () {
      const marker = 'SECRET_PAYLOAD_MARKER';
      final candidateSlotA = _valid(
        DownloadStorageSlot.a,
        payload: '{"marker":"$marker"}',
      );
      final candidateSlotB = _valid(
        DownloadStorageSlot.b,
        payload: '{"marker":"$marker"}',
      );
      final candidate = _resolve(candidateSlotA, candidateSlotB);

      final blockedSlotA = _valid(
        DownloadStorageSlot.a,
        generation: 5,
        queueRevision: 1,
        payload: '{"marker":"$marker"}',
      );
      final blockedSlotB = _valid(
        DownloadStorageSlot.b,
        generation: 5,
        queueRevision: 2,
        payload: '{"marker":"$marker"}',
      );
      final blocked = _resolve(blockedSlotA, blockedSlotB);

      final initialization = _resolve(
        _absent(DownloadStorageSlot.a),
        _absent(DownloadStorageSlot.b),
      );

      expect(
        candidate.toString(),
        contains('DownloadStoreRecoveryCandidateDecision'),
      );
      expect(
        candidate.toString(),
        contains('equalGenerationIdenticalSnapshots'),
      );
      expect(candidate.toString(), isNot(contains(marker)));
      expect(
        blocked.toString(),
        contains('DownloadStoreRecoveryBlockedDecision'),
      );
      expect(blocked.toString(), contains('ambiguousSnapshotGeneration'));
      expect(blocked.toString(), isNot(contains(marker)));
      expect(
        initialization.toString(),
        contains('DownloadStoreRecoveryInitializationUndeterminedDecision'),
      );
      expect(initialization.toString(), isNot(contains(marker)));
    });
  });

  group('DownloadStoreRecoveryDecisionResolver matrix', () {
    test('A + A produces initialization undetermined', () {
      final slotA = _absent(DownloadStorageSlot.a);
      final slotB = _absent(DownloadStorageSlot.b);

      final report = _resolve(slotA, slotB);

      _expectInitializationUndetermined(report, slotA: slotA, slotB: slotB);
    });

    test('A + V selects Slot B as sole valid inspection', () {
      final slotA = _absent(DownloadStorageSlot.a);
      final slotB = _valid(DownloadStorageSlot.b);

      _expectCandidate(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        candidateSlot: DownloadStorageSlot.b,
        reason: DownloadStoreRecoveryCandidateReason.soleValidSnapshot,
        expectedCandidate: slotB,
      );
    });

    test('V + A selects Slot A as sole valid inspection', () {
      final slotA = _valid(DownloadStorageSlot.a);
      final slotB = _absent(DownloadStorageSlot.b);

      _expectCandidate(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        candidateSlot: DownloadStorageSlot.a,
        reason: DownloadStoreRecoveryCandidateReason.soleValidSnapshot,
        expectedCandidate: slotA,
      );
    });

    test('A + F is blocked by unsupported future schema', () {
      final slotA = _absent(DownloadStorageSlot.a);
      final slotB = _future(DownloadStorageSlot.b);

      _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.unsupportedFutureSchema},
      );
    });

    test('A + C is blocked by corrupt or partial snapshot', () {
      final slotA = _absent(DownloadStorageSlot.a);
      final slotB = _corrupt(DownloadStorageSlot.b);

      _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.corruptOrPartialSnapshot},
      );
    });

    test('F + V fails closed with unsupported future schema', () {
      final slotA = _future(DownloadStorageSlot.a);
      final slotB = _valid(DownloadStorageSlot.b);

      _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.unsupportedFutureSchema},
      );
    });

    test('V + F fails closed with unsupported future schema', () {
      final slotA = _valid(DownloadStorageSlot.a);
      final slotB = _future(DownloadStorageSlot.b);

      _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.unsupportedFutureSchema},
      );
    });

    test('C + V fails closed with corrupt or partial snapshot', () {
      final slotA = _corrupt(DownloadStorageSlot.a);
      final slotB = _valid(DownloadStorageSlot.b);

      _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.corruptOrPartialSnapshot},
      );
    });

    test('V + C fails closed with corrupt or partial snapshot', () {
      final slotA = _valid(DownloadStorageSlot.a);
      final slotB = _corrupt(DownloadStorageSlot.b);

      _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.corruptOrPartialSnapshot},
      );
    });

    test('F + A is blocked by unsupported future schema', () {
      final slotA = _future(DownloadStorageSlot.a);
      final slotB = _absent(DownloadStorageSlot.b);

      _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.unsupportedFutureSchema},
      );
    });

    test('C + A is blocked by corrupt or partial snapshot', () {
      final slotA = _corrupt(DownloadStorageSlot.a);
      final slotB = _absent(DownloadStorageSlot.b);

      _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.corruptOrPartialSnapshot},
      );
    });

    test('F + F preserves one distinct unsupportedFutureSchema reason', () {
      final slotA = _future(DownloadStorageSlot.a);
      final slotB = _future(DownloadStorageSlot.b);

      final blocked = _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.unsupportedFutureSchema},
      );
      expect(blocked.blockReasons, hasLength(1));
    });

    test('C + C preserves one distinct corruptOrPartialSnapshot reason', () {
      final slotA = _corrupt(DownloadStorageSlot.a);
      final slotB = _corrupt(DownloadStorageSlot.b);

      final blocked = _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.corruptOrPartialSnapshot},
      );
      expect(blocked.blockReasons, hasLength(1));
    });

    test('F + C preserves both independent reasons', () {
      final slotA = _future(DownloadStorageSlot.a);
      final slotB = _corrupt(DownloadStorageSlot.b);

      final blocked = _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {
          DownloadStoreBlockReason.unsupportedFutureSchema,
          DownloadStoreBlockReason.corruptOrPartialSnapshot,
        },
      );
      expect(blocked.blockReasons, hasLength(2));
    });

    test('C + F preserves both independent reasons', () {
      final slotA = _corrupt(DownloadStorageSlot.a);
      final slotB = _future(DownloadStorageSlot.b);

      final blocked = _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {
          DownloadStoreBlockReason.unsupportedFutureSchema,
          DownloadStoreBlockReason.corruptOrPartialSnapshot,
        },
      );
      expect(blocked.blockReasons, hasLength(2));
    });

    test('V + V selects Slot A when its generation is higher', () {
      final slotA = _valid(
        DownloadStorageSlot.a,
        generation: 2,
        writtenAt: _writtenAt,
      );
      final slotB = _valid(
        DownloadStorageSlot.b,
        generation: 1,
        writtenAt: _laterWrittenAt,
      );

      _expectCandidate(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        candidateSlot: DownloadStorageSlot.a,
        reason: DownloadStoreRecoveryCandidateReason.higherGeneration,
        expectedCandidate: slotA,
      );
    });

    test('V + V selects Slot B when its generation is higher', () {
      final slotA = _valid(
        DownloadStorageSlot.a,
        generation: 1,
        writtenAt: _laterWrittenAt,
      );
      final slotB = _valid(
        DownloadStorageSlot.b,
        generation: 2,
        writtenAt: _writtenAt,
      );

      _expectCandidate(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        candidateSlot: DownloadStorageSlot.b,
        reason: DownloadStoreRecoveryCandidateReason.higherGeneration,
        expectedCandidate: slotB,
      );
    });

    test('V + V selects higher generation when snapshot contents match', () {
      final slotA = _valid(
        DownloadStorageSlot.a,
        generation: 4,
        queueRevision: 2,
      );
      final slotB = _valid(
        DownloadStorageSlot.b,
        generation: 3,
        queueRevision: 2,
      );

      expect(slotA.snapshot.engineSnapshot, slotB.snapshot.engineSnapshot);
      _expectCandidate(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        candidateSlot: DownloadStorageSlot.a,
        reason: DownloadStoreRecoveryCandidateReason.higherGeneration,
        expectedCandidate: slotA,
      );
    });

    test(
      'V + V equal generations and snapshots select Slot A deterministically',
      () {
        final slotA = _valid(
          DownloadStorageSlot.a,
          generation: 7,
          writtenAt: _laterWrittenAt,
        );
        final slotB = _valid(
          DownloadStorageSlot.b,
          generation: 7,
          writtenAt: _writtenAt,
        );

        expect(slotA.snapshot, slotB.snapshot);
        expect(slotA.envelope, isNot(slotB.envelope));
        _expectCandidate(
          _resolve(slotA, slotB),
          slotA: slotA,
          slotB: slotB,
          candidateSlot: DownloadStorageSlot.a,
          reason: DownloadStoreRecoveryCandidateReason
              .equalGenerationIdenticalSnapshots,
          expectedCandidate: slotA,
        );
      },
    );

    test('V + V equal generations ignore a later Slot B writtenAt and select '
        'Slot A', () {
      final slotA = _valid(
        DownloadStorageSlot.a,
        generation: 7,
        writtenAt: _writtenAt,
      );
      final slotB = _valid(
        DownloadStorageSlot.b,
        generation: 7,
        writtenAt: _laterWrittenAt,
      );

      expect(slotA.snapshot, slotB.snapshot);
      expect(slotA.envelope, isNot(slotB.envelope));
      _expectCandidate(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        candidateSlot: DownloadStorageSlot.a,
        reason: DownloadStoreRecoveryCandidateReason
            .equalGenerationIdenticalSnapshots,
        expectedCandidate: slotA,
      );
    });

    test('V + V equal generations with different snapshots are ambiguous', () {
      final slotA = _valid(
        DownloadStorageSlot.a,
        generation: 5,
        queueRevision: 1,
      );
      final slotB = _valid(
        DownloadStorageSlot.b,
        generation: 5,
        queueRevision: 2,
      );

      expect(slotA.snapshot, isNot(slotB.snapshot));
      final blocked = _expectBlocked(
        _resolve(slotA, slotB),
        slotA: slotA,
        slotB: slotB,
        expectedReasons: {DownloadStoreBlockReason.ambiguousSnapshotGeneration},
      );
      expect(blocked.blockReasons, hasLength(1));

      final reversedSlotA = _valid(
        DownloadStorageSlot.a,
        generation: 5,
        queueRevision: 2,
      );
      final reversedSlotB = _valid(
        DownloadStorageSlot.b,
        generation: 5,
        queueRevision: 1,
      );
      final reversedContent = _expectBlocked(
        _resolve(reversedSlotA, reversedSlotB),
        slotA: reversedSlotA,
        slotB: reversedSlotB,
        expectedReasons: {DownloadStoreBlockReason.ambiguousSnapshotGeneration},
      );
      expect(reversedContent.blockReasons, hasLength(1));
    });

    test('repeated resolver calls produce equal reports and hashCodes', () {
      final candidateFirst = _resolve(
        _valid(DownloadStorageSlot.a, generation: 2),
        _absent(DownloadStorageSlot.b),
      );
      final candidateSecond = _resolve(
        _valid(DownloadStorageSlot.a, generation: 2),
        _absent(DownloadStorageSlot.b),
      );
      expect(candidateFirst, candidateSecond);
      expect(candidateFirst.hashCode, candidateSecond.hashCode);

      final blockedFirst = _resolve(
        _future(DownloadStorageSlot.a),
        _corrupt(DownloadStorageSlot.b),
      );
      final blockedSecond = _resolve(
        _future(DownloadStorageSlot.a),
        _corrupt(DownloadStorageSlot.b),
      );
      expect(blockedFirst, blockedSecond);
      expect(blockedFirst.hashCode, blockedSecond.hashCode);

      final initializationFirst = _resolve(
        _absent(DownloadStorageSlot.a),
        _absent(DownloadStorageSlot.b),
      );
      final initializationSecond = _resolve(
        _absent(DownloadStorageSlot.a),
        _absent(DownloadStorageSlot.b),
      );
      expect(initializationFirst, initializationSecond);
      expect(initializationFirst.hashCode, initializationSecond.hashCode);
    });
  });

  group('DownloadStoreRecoveryDecisionResolver provenance', () {
    test('rejects Slot B result supplied as slotA', () {
      expect(
        () => _resolve(
          _absent(DownloadStorageSlot.b),
          _absent(DownloadStorageSlot.b),
        ),
        throwsArgumentError,
      );
    });

    test('rejects Slot A result supplied as slotB', () {
      expect(
        () => _resolve(
          _absent(DownloadStorageSlot.a),
          _absent(DownloadStorageSlot.a),
        ),
        throwsArgumentError,
      );
    });

    test('rejects swapped Slot B and Slot A results', () {
      expect(
        () => _resolve(
          _absent(DownloadStorageSlot.b),
          _absent(DownloadStorageSlot.a),
        ),
        throwsArgumentError,
      );
    });
  });
}
