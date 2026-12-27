import 'package:downly/features/download_engine/domain/entities/download_capabilities.dart';
import 'package:downly/features/download_engine/domain/entities/download_destination.dart';
import 'package:downly/features/download_engine/domain/entities/download_failure.dart';
import 'package:downly/features/download_engine/domain/entities/download_progress.dart';
import 'package:downly/features/download_engine/domain/entities/download_request.dart';
import 'package:downly/features/download_engine/domain/entities/download_task.dart';
import 'package:downly/features/download_engine/domain/enums/download_phase.dart';
import 'package:downly/features/download_engine/domain/enums/download_status.dart';

const fullCapabilities = DownloadCapabilities(
  canPause: true,
  canResume: true,
  supportsRangeRequests: true,
);

DownloadDestination testDestination() {
  return DownloadDestination(
    reference: 'app://downloads',
    displayName: 'Downloads',
  );
}

DownloadRequest testRequest({
  String url = 'https://example.com/files/video.mp4',
  String? title,
  String? fileName,
}) {
  return DownloadRequest.fromUrl(
    url,
    destination: testDestination(),
    title: title,
    fileName: fileName,
  );
}

DownloadTask testTask({
  String id = 'task-1',
  DownloadRequest? request,
  DownloadStatus status = DownloadStatus.queued,
  DownloadPhase? phase,
  DownloadProgress progress = DownloadProgress.initial,
  DownloadCapabilities? capabilities = DownloadCapabilities.none,
  int retryCount = 0,
  DownloadFailure? failure,
  int revision = 0,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  return DownloadTask(
    id: id,
    request: request ?? testRequest(),
    status: status,
    phase: phase,
    progress: progress,
    capabilities: capabilities,
    retryCount: retryCount,
    failure: failure,
    revision: revision,
    createdAt: createdAt ?? DateTime.utc(2026, 1, 1),
    updatedAt: updatedAt,
  );
}

DownloadTask testFailedTask({
  String id = 'task-1',
  DownloadFailure? failure,
  int retryCount = 0,
  int revision = 0,
  DateTime? createdAt,
  DownloadProgress progress = DownloadProgress.initial,
  DownloadCapabilities? capabilities = DownloadCapabilities.none,
}) {
  return testTask(
    id: id,
    status: DownloadStatus.failed,
    failure: failure ?? DownloadFailure.http(503),
    retryCount: retryCount,
    revision: revision,
    createdAt: createdAt,
    progress: progress,
    capabilities: capabilities,
  );
}
