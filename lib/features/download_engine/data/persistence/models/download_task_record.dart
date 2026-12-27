import '../../../domain/entities/download_destination.dart';
import '../../../domain/entities/download_failure.dart';
import '../../../domain/entities/download_progress.dart';
import '../../../domain/entities/download_request.dart';
import '../../../domain/entities/download_task.dart';
import '../../../domain/enums/download_phase.dart';
import '../../../domain/enums/download_status.dart';
import '../../../domain/values/download_numeric_limits.dart';
import 'download_capability_snapshot.dart';

/// Immutable persisted representation of one download task.
///
/// The record stores only an opaque secure-storage reference to the source
/// URL. It never stores the source URI, credentials, or request headers.
class DownloadTaskRecord {
  factory DownloadTaskRecord({
    required String id,
    required String sourceUrlReference,
    required DownloadDestination destination,
    String? title,
    String? fileName,
    DownloadStatus status = DownloadStatus.queued,
    DownloadPhase? phase,
    String receivedBytes = '0',
    String? totalBytes,
    DownloadCapabilitySnapshot? capabilitySnapshot,
    int retryCount = 0,
    DownloadFailure? failure,
    int revision = 0,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw ArgumentError.value(id, 'id', 'must not be empty');
    }
    _validateSourceUrlReference(sourceUrlReference);

    final parsedReceivedBytes = _parseByteCounter(
      receivedBytes,
      'receivedBytes',
    );
    final parsedTotalBytes = totalBytes == null
        ? null
        : _parseByteCounter(totalBytes, 'totalBytes');
    if (parsedTotalBytes != null && parsedReceivedBytes > parsedTotalBytes) {
      throw ArgumentError(
        'receivedBytes ($parsedReceivedBytes) must not exceed '
        'totalBytes ($parsedTotalBytes).',
      );
    }

    DownloadNumericLimits.requireNonNegative(retryCount, 'retryCount');
    DownloadNumericLimits.requireNonNegative(revision, 'revision');
    if (!createdAt.isUtc) {
      throw ArgumentError.value(createdAt, 'createdAt', 'must be in UTC');
    }
    final resolvedUpdatedAt = updatedAt ?? createdAt;
    if (!resolvedUpdatedAt.isUtc) {
      throw ArgumentError.value(
        resolvedUpdatedAt,
        'updatedAt',
        'must be in UTC',
      );
    }
    if (resolvedUpdatedAt.isBefore(createdAt)) {
      throw ArgumentError('updatedAt must not be before createdAt.');
    }

    if (status != DownloadStatus.downloading && phase != null) {
      throw ArgumentError(
        'An execution phase is only valid while downloading.',
      );
    }
    if (status == DownloadStatus.failed && failure == null) {
      throw ArgumentError('A failed task must include a failure.');
    }
    if (status != DownloadStatus.failed && failure != null) {
      throw ArgumentError('Only failed tasks may include a failure.');
    }

    return DownloadTaskRecord._(
      id: normalizedId,
      sourceUrlReference: sourceUrlReference,
      destination: destination,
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
      createdAt: createdAt,
      updatedAt: resolvedUpdatedAt,
    );
  }

  const DownloadTaskRecord._({
    required this.id,
    required this.sourceUrlReference,
    required this.destination,
    required this.title,
    required this.fileName,
    required this.status,
    required this.phase,
    required this.receivedBytes,
    required this.totalBytes,
    required this.capabilitySnapshot,
    required this.retryCount,
    required this.failure,
    required this.revision,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a persisted record from [task] without copying its source URI.
  factory DownloadTaskRecord.fromTask(
    DownloadTask task, {
    required String sourceUrlReference,
  }) {
    final progress = task.progress;
    final capabilities = task.capabilities;
    return DownloadTaskRecord(
      id: task.id,
      sourceUrlReference: sourceUrlReference,
      destination: task.destination,
      title: task.request.title,
      fileName: task.request.fileName,
      status: task.status,
      phase: task.phase,
      receivedBytes: _formatByteCounter(
        progress.receivedBytes,
        'progress.receivedBytes',
      ),
      totalBytes: progress.totalBytes == null
          ? null
          : _formatByteCounter(progress.totalBytes!, 'progress.totalBytes'),
      capabilitySnapshot: capabilities == null
          ? null
          : DownloadCapabilitySnapshot.fromCapabilities(capabilities),
      retryCount: task.retryCount,
      failure: task.failure,
      revision: task.revision,
      createdAt: task.createdAt.toUtc(),
      updatedAt: task.updatedAt.toUtc(),
    );
  }

  final String id;
  final String sourceUrlReference;
  final DownloadDestination destination;
  final String? title;
  final String? fileName;
  final DownloadStatus status;
  final DownloadPhase? phase;
  final String receivedBytes;
  final String? totalBytes;
  final DownloadCapabilitySnapshot? capabilitySnapshot;
  final int retryCount;
  final DownloadFailure? failure;
  final int revision;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Reconstructs a runtime task using the injected [sourceUri].
  ///
  /// The source URI must be resolved outside this model. Hydrated tasks always
  /// have unknown runtime capabilities, even when diagnostic capability data
  /// was persisted.
  DownloadTask hydrate({required Uri sourceUri}) {
    final request = DownloadRequest(
      sourceUri: sourceUri,
      destination: destination,
      title: title,
      fileName: fileName,
    );
    return DownloadTask(
      id: id,
      request: request,
      status: status,
      phase: phase,
      progress: DownloadProgress(
        receivedBytes: _parseByteCounter(receivedBytes, 'receivedBytes'),
        totalBytes: totalBytes == null
            ? null
            : _parseByteCounter(totalBytes!, 'totalBytes'),
      ),
      capabilities: null,
      retryCount: retryCount,
      failure: failure,
      revision: revision,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static void _validateSourceUrlReference(String reference) {
    if (reference.length != 32) {
      throw ArgumentError.value(
        reference,
        'sourceUrlReference',
        'must be exactly 32 lowercase hexadecimal characters',
      );
    }
    for (final codeUnit in reference.codeUnits) {
      final isDigit = codeUnit >= 0x30 && codeUnit <= 0x39;
      final isLowercaseHexLetter = codeUnit >= 0x61 && codeUnit <= 0x66;
      if (!isDigit && !isLowercaseHexLetter) {
        throw ArgumentError.value(
          reference,
          'sourceUrlReference',
          'must be exactly 32 lowercase hexadecimal characters',
        );
      }
    }
  }

  static String _formatByteCounter(int value, String name) {
    return DownloadNumericLimits.requireNonNegative(value, name).toString();
  }

  static int _parseByteCounter(String value, String name) {
    if (value.isEmpty) {
      throw ArgumentError.value(
        value,
        name,
        'must be a canonical unsigned decimal string',
      );
    }
    if (value == '0') return 0;
    if (value.codeUnitAt(0) == 0x30) {
      throw ArgumentError.value(value, name, 'must not contain leading zeros');
    }

    var result = 0;
    for (final codeUnit in value.codeUnits) {
      if (codeUnit < 0x30 || codeUnit > 0x39) {
        throw ArgumentError.value(
          value,
          name,
          'must be a canonical unsigned decimal string',
        );
      }
      final digit = codeUnit - 0x30;
      if (result > (DownloadNumericLimits.maxSafeInteger - digit) ~/ 10) {
        throw RangeError(
          '$name ($value) must not exceed '
          '${DownloadNumericLimits.maxSafeInteger}.',
        );
      }
      result = result * 10 + digit;
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      other is DownloadTaskRecord &&
      other.id == id &&
      other.sourceUrlReference == sourceUrlReference &&
      other.destination == destination &&
      other.title == title &&
      other.fileName == fileName &&
      other.status == status &&
      other.phase == phase &&
      other.receivedBytes == receivedBytes &&
      other.totalBytes == totalBytes &&
      other.capabilitySnapshot == capabilitySnapshot &&
      other.retryCount == retryCount &&
      other.failure == failure &&
      other.revision == revision &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    sourceUrlReference,
    destination,
    title,
    fileName,
    status,
    phase,
    receivedBytes,
    totalBytes,
    capabilitySnapshot,
    retryCount,
    failure,
    revision,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'DownloadTaskRecord(id: $id, status: $status, phase: $phase, '
      'revision: $revision)';
}
