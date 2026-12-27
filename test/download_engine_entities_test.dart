import 'package:downly/features/download_engine/domain/entities/download_capabilities.dart';
import 'package:downly/features/download_engine/domain/entities/download_destination.dart';
import 'package:downly/features/download_engine/domain/entities/executor_snapshot.dart';
import 'package:downly/features/download_engine/domain/entities/prepared_destination.dart';
import 'package:downly/features/download_engine/domain/entities/published_artifact.dart';
import 'package:downly/features/download_engine/domain/enums/download_phase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadDestination', () {
    test('normalizes and compares opaque destinations', () {
      final first = DownloadDestination(
        reference: '  app://downloads  ',
        displayName: '  Downloads  ',
      );
      final second = DownloadDestination(
        reference: 'app://downloads',
        displayName: 'Downloads',
      );

      expect(first.reference, 'app://downloads');
      expect(first.displayName, 'Downloads');
      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('rejects blank references and display names', () {
      expect(
        () => DownloadDestination(reference: ' ', displayName: 'Downloads'),
        throwsArgumentError,
      );
      expect(
        () =>
            DownloadDestination(reference: 'app://downloads', displayName: ' '),
        throwsArgumentError,
      );
    });
  });

  group('DownloadCapabilities', () {
    test('defaults every capability to unsupported', () {
      expect(DownloadCapabilities.none.canPause, isFalse);
      expect(DownloadCapabilities.none.canResume, isFalse);
      expect(DownloadCapabilities.none.supportsRangeRequests, isFalse);
      expect(const DownloadCapabilities(), DownloadCapabilities.none);
    });

    test('preserves reported capabilities and equality', () {
      const capabilities = DownloadCapabilities(
        canPause: true,
        canResume: true,
        supportsRangeRequests: true,
      );
      expect(capabilities.canPause, isTrue);
      expect(capabilities.canResume, isTrue);
      expect(capabilities.supportsRangeRequests, isTrue);
      expect(
        const DownloadCapabilities(canPause: true),
        isNot(equals(capabilities)),
      );
    });
  });

  group('Destination store value objects', () {
    test('PreparedDestination validates and compares references', () {
      final prepared = PreparedDestination(reference: ' staging://one ');
      expect(prepared.reference, 'staging://one');
      expect(prepared, PreparedDestination(reference: 'staging://one'));
      expect(() => PreparedDestination(reference: ' '), throwsArgumentError);
    });

    test('PublishedArtifact validates fields and compares values', () {
      final artifact = PublishedArtifact(
        reference: 'media://one',
        displayName: ' clip.mp4 ',
        sizeInBytes: 1024,
      );
      expect(artifact.reference, 'media://one');
      expect(artifact.displayName, 'clip.mp4');
      expect(artifact.sizeInBytes, 1024);
      expect(
        artifact,
        PublishedArtifact(
          reference: 'media://one',
          displayName: 'clip.mp4',
          sizeInBytes: 1024,
        ),
      );
      expect(
        () => PublishedArtifact(reference: ' ', displayName: 'clip.mp4'),
        throwsArgumentError,
      );
      expect(
        () => PublishedArtifact(reference: 'media://one', displayName: ' '),
        throwsArgumentError,
      );
      expect(
        () => PublishedArtifact(
          reference: 'media://one',
          displayName: 'clip.mp4',
          sizeInBytes: -1,
        ),
        throwsArgumentError,
      );
    });

    test('ExecutorSnapshot validates task id and preserves fields', () {
      final snapshot = ExecutorSnapshot(
        taskId: ' task-1 ',
        phase: DownloadPhase.transferring,
      );
      expect(snapshot.taskId, 'task-1');
      expect(snapshot.phase, DownloadPhase.transferring);
      expect(
        snapshot,
        ExecutorSnapshot(taskId: 'task-1', phase: DownloadPhase.transferring),
      );
      expect(
        () => ExecutorSnapshot(taskId: ' ', phase: DownloadPhase.preparing),
        throwsArgumentError,
      );
    });
  });
}
