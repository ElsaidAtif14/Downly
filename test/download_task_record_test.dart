import 'package:downly/features/download_engine/data/persistence/models/download_capability_snapshot.dart';
import 'package:downly/features/download_engine/data/persistence/models/download_task_record.dart';
import 'package:downly/features/download_engine/domain/entities/download_destination.dart';
import 'package:downly/features/download_engine/domain/entities/download_failure.dart';
import 'package:downly/features/download_engine/domain/entities/download_progress.dart';
import 'package:downly/features/download_engine/domain/enums/download_phase.dart';
import 'package:downly/features/download_engine/domain/enums/download_status.dart';
import 'package:downly/features/download_engine/domain/values/download_numeric_limits.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

const _validReference = '0123456789abcdef0123456789abcdef';
const _maxSafeIntegerText = '9007199254740991';
final _defaultCreatedAt = DateTime.utc(2026, 1, 1);

DownloadTaskRecord _record({
  String id = 'task-1',
  String sourceUrlReference = _validReference,
  DownloadDestination? destination,
  String? title = 'Clip',
  String? fileName = 'clip.mp4',
  DownloadStatus status = DownloadStatus.queued,
  DownloadPhase? phase,
  String receivedBytes = '0',
  String? totalBytes,
  DownloadCapabilitySnapshot? capabilitySnapshot,
  int retryCount = 0,
  DownloadFailure? failure,
  int revision = 0,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final resolvedCreatedAt = createdAt ?? _defaultCreatedAt;
  return DownloadTaskRecord(
    id: id,
    sourceUrlReference: sourceUrlReference,
    destination: destination ?? testDestination(),
    title: title,
    fileName: fileName,
    status: status,
    phase: phase,
    receivedBytes: receivedBytes,
    totalBytes: totalBytes,
    capabilitySnapshot: capabilitySnapshot,
    retryCount: retryCount,
    failure: failure,
    revision: revision,
    createdAt: resolvedCreatedAt,
    updatedAt: updatedAt ?? resolvedCreatedAt,
  );
}

void main() {
  group('DownloadTaskRecord', () {
    test(
      'accepts a valid opaque source reference and rejects invalid ones',
      () {
        final record = _record(sourceUrlReference: _validReference);
        expect(record.sourceUrlReference, _validReference);

        for (final invalidReference in [
          '',
          '0000000000000000000000000000000',
          '000000000000000000000000000000000',
          _validReference.toUpperCase(),
          '${_validReference.substring(1)}g',
          ' $_validReference',
        ]) {
          expect(
            () => _record(sourceUrlReference: invalidReference),
            throwsArgumentError,
            reason: invalidReference,
          );
        }
      },
    );

    test('accepts canonical unsigned decimal byte counters', () {
      expect(_record(receivedBytes: '0').receivedBytes, '0');
      expect(_record(receivedBytes: '1').receivedBytes, '1');

      final maximum = _record(
        receivedBytes: _maxSafeIntegerText,
        totalBytes: _maxSafeIntegerText,
      );
      expect(maximum.receivedBytes, _maxSafeIntegerText);
      expect(maximum.totalBytes, _maxSafeIntegerText);

      final equalBounds = _record(receivedBytes: '10', totalBytes: '10');
      expect(equalBounds.receivedBytes, '10');
      expect(equalBounds.totalBytes, '10');
      expect(_record(receivedBytes: '5').totalBytes, isNull);
    });

    test('rejects non-canonical and overflowing byte counter strings', () {
      for (final invalidCounter in [
        '',
        '00',
        '01',
        '-1',
        '+1',
        ' 1',
        '1 ',
        '1\n',
        '1.0',
        '1a',
        '9007199254740992',
        '999999999999999999999999999999',
      ]) {
        expect(
          () => _record(receivedBytes: invalidCounter),
          throwsArgumentError,
          reason: 'receivedBytes "$invalidCounter" must be rejected',
        );
        expect(
          () => _record(totalBytes: invalidCounter),
          throwsArgumentError,
          reason: 'totalBytes "$invalidCounter" must be rejected',
        );
      }
    });

    test('rejects receivedBytes larger than totalBytes', () {
      expect(
        () => _record(receivedBytes: '11', totalBytes: '10'),
        throwsArgumentError,
      );
      expect(
        () => _record(
          receivedBytes: _maxSafeIntegerText,
          totalBytes: '9007199254740990',
        ),
        throwsArgumentError,
      );
    });

    test('converts domain progress integers to canonical decimal strings', () {
      final zeroRecord = DownloadTaskRecord.fromTask(
        testTask(progress: DownloadProgress.initial),
        sourceUrlReference: _validReference,
      );
      expect(zeroRecord.receivedBytes, '0');
      expect(zeroRecord.totalBytes, isNull);

      final unknownTotalRecord = DownloadTaskRecord.fromTask(
        testTask(progress: DownloadProgress(receivedBytes: 42)),
        sourceUrlReference: _validReference,
      );
      expect(unknownTotalRecord.receivedBytes, '42');
      expect(unknownTotalRecord.totalBytes, isNull);

      final maxRecord = DownloadTaskRecord.fromTask(
        testTask(
          progress: DownloadProgress(
            receivedBytes: DownloadNumericLimits.maxSafeInteger,
            totalBytes: DownloadNumericLimits.maxSafeInteger,
          ),
        ),
        sourceUrlReference: _validReference,
      );
      expect(maxRecord.receivedBytes, _maxSafeIntegerText);
      expect(maxRecord.totalBytes, _maxSafeIntegerText);

      expect(
        () => DownloadTaskRecord.fromTask(
          testTask(
            progress: DownloadProgress(
              receivedBytes: DownloadNumericLimits.maxSafeInteger + 1,
            ),
          ),
          sourceUrlReference: _validReference,
        ),
        throwsArgumentError,
      );
    });

    test('enforces retryCount and revision safe integer limits', () {
      final maximum = _record(
        retryCount: DownloadNumericLimits.maxSafeInteger,
        revision: DownloadNumericLimits.maxSafeInteger,
      );
      expect(maximum.retryCount, DownloadNumericLimits.maxSafeInteger);
      expect(maximum.revision, DownloadNumericLimits.maxSafeInteger);

      for (final invalidValue in [
        -1,
        DownloadNumericLimits.maxSafeInteger + 1,
      ]) {
        expect(
          () => _record(retryCount: invalidValue),
          throwsRangeError,
          reason: 'retryCount $invalidValue',
        );
        expect(
          () => _record(revision: invalidValue),
          throwsRangeError,
          reason: 'revision $invalidValue',
        );
      }

      expect(
        () => DownloadTaskRecord.fromTask(
          testTask(retryCount: DownloadNumericLimits.maxSafeInteger + 1),
          sourceUrlReference: _validReference,
        ),
        throwsRangeError,
      );
      expect(
        () => DownloadTaskRecord.fromTask(
          testTask(revision: DownloadNumericLimits.maxSafeInteger + 1),
          sourceUrlReference: _validReference,
        ),
        throwsRangeError,
      );
    });

    test('requires UTC timestamps with updatedAt not before createdAt', () {
      final createdAt = DateTime.utc(2026, 1, 1, 12);
      final updatedAt = DateTime.utc(2026, 1, 1, 13);
      final valid = _record(createdAt: createdAt, updatedAt: updatedAt);
      expect(valid.createdAt, createdAt);
      expect(valid.updatedAt, updatedAt);

      expect(
        () => _record(createdAt: DateTime(2026, 1, 1)),
        throwsArgumentError,
      );
      expect(
        () => _record(updatedAt: DateTime(2026, 1, 1)),
        throwsArgumentError,
      );
      expect(
        () => _record(
          createdAt: DateTime.utc(2026, 1, 2),
          updatedAt: DateTime.utc(2026, 1, 1),
        ),
        throwsArgumentError,
      );
    });

    test('normalizes task timestamps to UTC in fromTask', () {
      final localCreatedAt = DateTime(2026, 1, 1, 12);
      final localUpdatedAt = DateTime(2026, 1, 1, 13);
      final record = DownloadTaskRecord.fromTask(
        testTask(createdAt: localCreatedAt, updatedAt: localUpdatedAt),
        sourceUrlReference: _validReference,
      );

      expect(record.createdAt.isUtc, isTrue);
      expect(record.createdAt, localCreatedAt.toUtc());
      expect(record.updatedAt.isUtc, isTrue);
      expect(record.updatedAt, localUpdatedAt.toUtc());
    });

    test('enforces status, phase, and failure lifecycle invariants', () {
      expect(
        () => _record(
          status: DownloadStatus.queued,
          phase: DownloadPhase.preparing,
        ),
        throwsArgumentError,
      );
      expect(() => _record(status: DownloadStatus.failed), throwsArgumentError);
      expect(
        () => _record(
          status: DownloadStatus.queued,
          failure: DownloadFailure.network(),
        ),
        throwsArgumentError,
      );
      expect(
        () => _record(
          status: DownloadStatus.downloading,
          failure: DownloadFailure.network(),
        ),
        throwsArgumentError,
      );

      final downloading = _record(
        status: DownloadStatus.downloading,
        phase: DownloadPhase.transferring,
      );
      expect(downloading.phase, DownloadPhase.transferring);

      final failure = DownloadFailure.http(503);
      final failed = _record(status: DownloadStatus.failed, failure: failure);
      expect(failed.failure, failure);
    });

    test(
      'fromTask stores only the opaque reference and preserves metadata',
      () {
        const secretUrl =
            'https://cdn.example.com/private/clip.mp4?token=SECRET';
        final task = testTask(
          id: 'task-42',
          request: testRequest(
            url: secretUrl,
            title: '  Clip  ',
            fileName: ' clip.mp4 ',
          ),
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          progress: DownloadProgress(receivedBytes: 123, totalBytes: 456),
          capabilities: fullCapabilities,
          retryCount: 2,
          revision: 7,
          createdAt: DateTime.utc(2026, 1, 1, 12),
          updatedAt: DateTime.utc(2026, 1, 1, 13),
        );

        final record = DownloadTaskRecord.fromTask(
          task,
          sourceUrlReference: _validReference,
        );

        expect(record.id, 'task-42');
        expect(record.sourceUrlReference, _validReference);
        expect(record.destination, task.destination);
        expect(record.title, 'Clip');
        expect(record.fileName, 'clip.mp4');
        expect(record.status, DownloadStatus.downloading);
        expect(record.phase, DownloadPhase.transferring);
        expect(record.receivedBytes, '123');
        expect(record.totalBytes, '456');
        expect(
          record.capabilitySnapshot,
          const DownloadCapabilitySnapshot(
            canPause: true,
            canResume: true,
            supportsRangeRequests: true,
          ),
        );
        expect(record.retryCount, 2);
        expect(record.revision, 7);
        expect(record.createdAt, DateTime.utc(2026, 1, 1, 12));
        expect(record.updatedAt, DateTime.utc(2026, 1, 1, 13));
        expect(record.toString(), isNot(contains('SECRET')));
        expect(record.toString(), isNot(contains('cdn.example.com')));

        final sameMetadataFromDifferentUrl = DownloadTaskRecord.fromTask(
          testTask(
            id: 'task-42',
            request: testRequest(
              url: 'https://other.example.com/other.mp4',
              title: 'Clip',
              fileName: 'clip.mp4',
            ),
            status: DownloadStatus.downloading,
            phase: DownloadPhase.transferring,
            progress: DownloadProgress(receivedBytes: 123, totalBytes: 456),
            capabilities: fullCapabilities,
            retryCount: 2,
            revision: 7,
            createdAt: DateTime.utc(2026, 1, 1, 12),
            updatedAt: DateTime.utc(2026, 1, 1, 13),
          ),
          sourceUrlReference: _validReference,
        );
        expect(record, sameMetadataFromDifferentUrl);
        expect(record.hashCode, sameMetadataFromDifferentUrl.hashCode);
      },
    );

    test('hydrates a valid runtime task with unknown capabilities', () {
      final original = testTask(
        id: 'task-1',
        request: testRequest(title: 'Clip', fileName: 'clip.mp4'),
        status: DownloadStatus.downloading,
        phase: DownloadPhase.transferring,
        progress: DownloadProgress(receivedBytes: 42, totalBytes: 100),
        capabilities: fullCapabilities,
        retryCount: 1,
        revision: 3,
        createdAt: DateTime.utc(2026, 1, 1, 12),
        updatedAt: DateTime.utc(2026, 1, 1, 13),
      );
      final record = DownloadTaskRecord.fromTask(
        original,
        sourceUrlReference: _validReference,
      );
      final sourceUri = Uri.parse(
        'https://restored.example.com/files/clip.mp4?version=2',
      );

      final hydrated = record.hydrate(sourceUri: sourceUri);

      expect(record.capabilitySnapshot, isNotNull);
      expect(hydrated.id, original.id);
      expect(hydrated.sourceUri, sourceUri);
      expect(hydrated.destination, original.destination);
      expect(hydrated.request.title, 'Clip');
      expect(hydrated.request.fileName, 'clip.mp4');
      expect(hydrated.status, DownloadStatus.downloading);
      expect(hydrated.phase, DownloadPhase.transferring);
      expect(hydrated.progress, original.progress);
      expect(hydrated.capabilities, isNull);
      expect(hydrated.retryCount, 1);
      expect(hydrated.revision, 3);
      expect(hydrated.createdAt, original.createdAt);
      expect(hydrated.updatedAt, original.updatedAt);
    });

    test('hydrates failed task metadata without treating capabilities as authority', () {
      final failure = DownloadFailure.http(503);
      final original = testFailedTask(
        id: 'failed-task',
        failure: failure,
        retryCount: 2,
        revision: 4,
        capabilities: fullCapabilities,
      );
      final record = DownloadTaskRecord.fromTask(
        original,
        sourceUrlReference: _validReference,
      );

      final hydrated = record.hydrate(
        sourceUri: Uri.parse('https://example.com/file.mp4'),
      );

      expect(hydrated.status, DownloadStatus.failed);
      expect(hydrated.failure, failure);
      expect(hydrated.capabilities, isNull);
      expect(hydrated.retryCount, 2);
      expect(hydrated.revision, 4);
    });

    test('rejects invalid injected source URIs during hydration', () {
      final record = _record();

      for (final invalidUri in [
        Uri.parse('ftp://example.com/file.mp4'),
        Uri.parse('https://user:pass@example.com/file.mp4'),
        Uri.parse('relative/file.mp4'),
      ]) {
        expect(
          () => record.hydrate(sourceUri: invalidUri),
          throwsFormatException,
          reason: invalidUri.toString(),
        );
      }
    });

    test('implements equality and hashCode for all persisted fields', () {
      final createdAt = DateTime.utc(2026, 1, 1, 12);
      final updatedAt = DateTime.utc(2026, 1, 1, 13);
      const capabilities = DownloadCapabilitySnapshot(canPause: true);
      final base = _record(
        status: DownloadStatus.downloading,
        phase: DownloadPhase.transferring,
        receivedBytes: '10',
        totalBytes: '20',
        capabilitySnapshot: capabilities,
        retryCount: 1,
        revision: 2,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final same = _record(
        status: DownloadStatus.downloading,
        phase: DownloadPhase.transferring,
        receivedBytes: '10',
        totalBytes: '20',
        capabilitySnapshot: const DownloadCapabilitySnapshot(canPause: true),
        retryCount: 1,
        revision: 2,
        createdAt: DateTime.utc(2026, 1, 1, 12),
        updatedAt: DateTime.utc(2026, 1, 1, 13),
      );

      expect(base, same);
      expect(base.hashCode, same.hashCode);

      final variants = [
        _record(
          id: 'task-2',
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          sourceUrlReference: 'ffffffffffffffffffffffffffffffff',
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          destination: DownloadDestination(
            reference: 'app://other',
            displayName: 'Other',
          ),
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          title: null,
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          fileName: null,
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          status: DownloadStatus.queued,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.preparing,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '11',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 2,
          revision: 2,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 3,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
        _record(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: DateTime.utc(2026, 1, 2),
          updatedAt: DateTime.utc(2026, 1, 2),
        ),
        _record(
          status: DownloadStatus.downloading,
          phase: DownloadPhase.transferring,
          receivedBytes: '10',
          totalBytes: '20',
          capabilitySnapshot: capabilities,
          retryCount: 1,
          revision: 2,
          createdAt: createdAt,
          updatedAt: DateTime.utc(2026, 1, 2),
        ),
      ];

      for (final variant in variants) {
        expect(base, isNot(variant));
      }

      final failedWithHttp = _record(
        status: DownloadStatus.failed,
        failure: DownloadFailure.http(503),
      );
      final failedWithNetwork = _record(
        status: DownloadStatus.failed,
        failure: DownloadFailure.network(),
      );
      expect(failedWithHttp, isNot(failedWithNetwork));
    });
  });
}
