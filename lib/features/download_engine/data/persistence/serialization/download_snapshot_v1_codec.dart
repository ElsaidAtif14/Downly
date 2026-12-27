import 'dart:convert';

import '../../../domain/entities/download_destination.dart';
import '../../../domain/entities/download_failure.dart';
import '../../../domain/entities/download_queue_state.dart';
import '../../../domain/entities/download_retry_deadline.dart';
import '../../../domain/enums/download_phase.dart';
import '../../../domain/enums/download_status.dart';
import '../../../domain/values/download_numeric_limits.dart';
import '../models/download_capability_snapshot.dart';
import '../models/download_engine_snapshot.dart';
import '../models/download_task_record.dart';
import '../models/download_task_store_snapshot.dart';
import 'canonical_json_writer.dart';
import 'canonical_utc_timestamp.dart';

/// Strict canonical JSON codec for the Snapshot V1 persisted payload.
///
/// The payload contains only the root `generation` and `engineSnapshot`.
/// Envelope metadata, including the schema version and checksum, is outside
/// this codec. Source URLs are never persisted or reconstructed.
abstract final class DownloadSnapshotV1Codec {
  /// Payload schema version represented by this codec.
  static const int schemaVersion = 1;

  static const Set<String> _rootKeys = <String>{'engineSnapshot', 'generation'};
  static const Set<String> _engineSnapshotKeys = <String>{
    'queueState',
    'records',
  };
  static const Set<String> _queueStateKeys = <String>{
    'isPaused',
    'orderedTaskIds',
    'retryDeadlines',
    'revision',
    'updatedAt',
  };
  static const Set<String> _retryDeadlineKeys = <String>{
    'nextRetryAt',
    'taskId',
  };
  static const Set<String> _recordKeys = <String>{
    'capabilitySnapshot',
    'createdAt',
    'destination',
    'failure',
    'fileName',
    'id',
    'phase',
    'receivedBytes',
    'retryCount',
    'revision',
    'sourceUrlReference',
    'status',
    'title',
    'totalBytes',
    'updatedAt',
  };
  static const Set<String> _destinationKeys = <String>{
    'displayName',
    'reference',
  };
  static const Set<String> _failureKeys = <String>{
    'code',
    'httpStatusCode',
    'isRetryable',
    'message',
  };
  static const Set<String> _capabilitySnapshotKeys = <String>{
    'canPause',
    'canResume',
    'supportsRangeRequests',
  };

  static final RegExp _controlCharacters = RegExp(r'[\x00-\x1F\x7F]');

  /// Encodes [snapshot] as deterministic canonical Snapshot V1 payload JSON.
  ///
  /// Throws [ArgumentError] or [FormatException] when the snapshot contains
  /// values that cannot be represented by the canonical payload schema.
  static String encode(DownloadTaskStoreSnapshot snapshot) {
    final payload = <String, Object?>{
      'engineSnapshot': _encodeEngineSnapshot(snapshot.engineSnapshot),
      'generation': snapshot.generation,
    };
    return CanonicalJsonWriter.encode(payload);
  }

  /// Strictly decodes canonical Snapshot V1 payload JSON into immutable models.
  ///
  /// Throws [FormatException] for malformed, non-canonical, structurally
  /// invalid, or semantically invalid payloads.
  static DownloadTaskStoreSnapshot decode(String canonicalPayloadJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(canonicalPayloadJson);
    } on FormatException catch (error) {
      throw FormatException(
        'Snapshot payload is not valid JSON: ${error.message}',
        canonicalPayloadJson,
      );
    }

    final String canonicalJson;
    try {
      canonicalJson = CanonicalJsonWriter.encode(decoded);
    } on ArgumentError catch (error) {
      throw FormatException(
        'Snapshot payload contains an unsupported JSON value: $error',
        canonicalPayloadJson,
      );
    } on FormatException catch (error) {
      throw FormatException(
        'Snapshot payload contains an invalid JSON string: ${error.message}',
        canonicalPayloadJson,
      );
    }
    if (canonicalJson != canonicalPayloadJson) {
      throw FormatException(
        'Snapshot payload must be canonical JSON.',
        canonicalPayloadJson,
      );
    }

    try {
      final root = _requireObject(decoded, r'$', _rootKeys);
      final generation = _readNonNegativeSafeInteger(
        root['generation'],
        'generation',
      );
      final engineSnapshot = _decodeEngineSnapshot(root['engineSnapshot']);
      return DownloadTaskStoreSnapshot(
        generation: generation,
        engineSnapshot: engineSnapshot,
      );
    } on ArgumentError catch (error) {
      throw FormatException(
        'Snapshot payload violates download state invariants: $error',
        canonicalPayloadJson,
      );
    }
  }

  static Map<String, Object?> _encodeEngineSnapshot(
    DownloadEngineSnapshot snapshot,
  ) {
    return <String, Object?>{
      'queueState': _encodeQueueState(snapshot.queueState),
      'records': <Object?>[
        for (final record in snapshot.records) _encodeRecord(record),
      ],
    };
  }

  static Map<String, Object?> _encodeQueueState(DownloadQueueState state) {
    return <String, Object?>{
      'isPaused': state.isPaused,
      'orderedTaskIds': <Object?>[...state.orderedTaskIds],
      'retryDeadlines': <Object?>[
        for (final deadline in state.retryDeadlines)
          <String, Object?>{
            'nextRetryAt': CanonicalUtcTimestamp.formatUtc(
              deadline.nextRetryAt,
            ),
            'taskId': deadline.taskId,
          },
      ],
      'revision': state.revision,
      'updatedAt': CanonicalUtcTimestamp.formatUtc(state.updatedAt),
    };
  }

  static Map<String, Object?> _encodeRecord(DownloadTaskRecord record) {
    final title = _validateTitleForEncode(record.title);
    final fileName = _validateFileNameForEncode(record.fileName);
    final capabilitySnapshot = record.capabilitySnapshot;
    final failure = record.failure;

    return <String, Object?>{
      'capabilitySnapshot': capabilitySnapshot == null
          ? null
          : <String, Object?>{
              'canPause': capabilitySnapshot.canPause,
              'canResume': capabilitySnapshot.canResume,
              'supportsRangeRequests': capabilitySnapshot.supportsRangeRequests,
            },
      'createdAt': CanonicalUtcTimestamp.formatUtc(record.createdAt),
      'destination': <String, Object?>{
        'displayName': record.destination.displayName,
        'reference': record.destination.reference,
      },
      'failure': failure == null
          ? null
          : <String, Object?>{
              'code': failure.code,
              'httpStatusCode': failure.httpStatusCode,
              'isRetryable': failure.isRetryable,
              'message': failure.message,
            },
      'fileName': fileName,
      'id': record.id,
      'phase': record.phase?.name,
      'receivedBytes': record.receivedBytes,
      'retryCount': record.retryCount,
      'revision': record.revision,
      'sourceUrlReference': record.sourceUrlReference,
      'status': record.status.name,
      'title': title,
      'totalBytes': record.totalBytes,
      'updatedAt': CanonicalUtcTimestamp.formatUtc(record.updatedAt),
    };
  }

  static String? _validateTitleForEncode(String? value) {
    if (!_isValidCanonicalTitle(value)) {
      throw ArgumentError.value(
        value,
        'title',
        'must be null or a non-empty trimmed string',
      );
    }
    return value;
  }

  static String? _validateFileNameForEncode(String? value) {
    if (!_isValidCanonicalFileName(value)) {
      throw ArgumentError.value(
        value,
        'fileName',
        'must be null or a plain trimmed file name without path separators',
      );
    }
    return value;
  }

  static DownloadEngineSnapshot _decodeEngineSnapshot(Object? value) {
    final object = _requireObject(value, 'engineSnapshot', _engineSnapshotKeys);
    final queueState = _decodeQueueState(object['queueState']);
    final records = _requireArray(object['records'], 'engineSnapshot.records');
    final decodedRecords = <DownloadTaskRecord>[];
    for (var index = 0; index < records.length; index++) {
      decodedRecords.add(
        _decodeRecord(records[index], 'engineSnapshot.records[$index]'),
      );
    }
    return DownloadEngineSnapshot(
      records: decodedRecords,
      queueState: queueState,
    );
  }

  static DownloadQueueState _decodeQueueState(Object? value) {
    final object = _requireObject(
      value,
      'engineSnapshot.queueState',
      _queueStateKeys,
    );
    final isPaused = _requireBool(
      object['isPaused'],
      'engineSnapshot.queueState.isPaused',
    );
    final revision = _readNonNegativeSafeInteger(
      object['revision'],
      'engineSnapshot.queueState.revision',
    );
    final updatedAt = _readTimestamp(
      object['updatedAt'],
      'engineSnapshot.queueState.updatedAt',
    );

    final orderedTaskIdsJson = _requireArray(
      object['orderedTaskIds'],
      'engineSnapshot.queueState.orderedTaskIds',
    );
    final orderedTaskIds = <String>[];
    for (var index = 0; index < orderedTaskIdsJson.length; index++) {
      orderedTaskIds.add(
        _requireCanonicalRequiredString(
          orderedTaskIdsJson[index],
          'engineSnapshot.queueState.orderedTaskIds[$index]',
        ),
      );
    }

    final retryDeadlinesJson = _requireArray(
      object['retryDeadlines'],
      'engineSnapshot.queueState.retryDeadlines',
    );
    final retryDeadlines = <DownloadRetryDeadline>[];
    for (var index = 0; index < retryDeadlinesJson.length; index++) {
      retryDeadlines.add(
        _decodeRetryDeadline(
          retryDeadlinesJson[index],
          'engineSnapshot.queueState.retryDeadlines[$index]',
        ),
      );
    }

    return DownloadQueueState(
      revision: revision,
      isPaused: isPaused,
      orderedTaskIds: orderedTaskIds,
      retryDeadlines: retryDeadlines,
      updatedAt: updatedAt,
    );
  }

  static DownloadRetryDeadline _decodeRetryDeadline(
    Object? value,
    String path,
  ) {
    final object = _requireObject(value, path, _retryDeadlineKeys);
    final taskId = _requireCanonicalRequiredString(
      object['taskId'],
      '$path.taskId',
    );
    final nextRetryAt = _readTimestamp(
      object['nextRetryAt'],
      '$path.nextRetryAt',
    );
    return DownloadRetryDeadline(taskId: taskId, nextRetryAt: nextRetryAt);
  }

  static DownloadTaskRecord _decodeRecord(Object? value, String path) {
    final object = _requireObject(value, path, _recordKeys);

    final id = _requireCanonicalRequiredString(object['id'], '$path.id');
    final sourceUrlReference = _requireSourceUrlReference(
      object['sourceUrlReference'],
      '$path.sourceUrlReference',
    );
    final destination = _decodeDestination(
      object['destination'],
      '$path.destination',
    );
    final title = _readOptionalTitle(object['title'], '$path.title');
    final fileName = _readOptionalFileName(
      object['fileName'],
      '$path.fileName',
    );
    final status = _readDownloadStatus(object['status'], '$path.status');
    final phase = _readOptionalDownloadPhase(object['phase'], '$path.phase');
    final receivedBytes = _requireCanonicalByteCounter(
      object['receivedBytes'],
      '$path.receivedBytes',
    );
    final totalBytes = object['totalBytes'] == null
        ? null
        : _requireCanonicalByteCounter(
            object['totalBytes'],
            '$path.totalBytes',
          );
    final capabilitySnapshot = _decodeCapabilitySnapshot(
      object['capabilitySnapshot'],
      '$path.capabilitySnapshot',
    );
    final retryCount = _readNonNegativeSafeInteger(
      object['retryCount'],
      '$path.retryCount',
    );
    final failure = _decodeFailure(object['failure'], '$path.failure');
    final revision = _readNonNegativeSafeInteger(
      object['revision'],
      '$path.revision',
    );
    final createdAt = _readTimestamp(object['createdAt'], '$path.createdAt');
    final updatedAt = _readTimestamp(object['updatedAt'], '$path.updatedAt');

    return DownloadTaskRecord(
      id: id,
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
      updatedAt: updatedAt,
    );
  }

  static DownloadDestination _decodeDestination(Object? value, String path) {
    final object = _requireObject(value, path, _destinationKeys);
    final reference = _requireCanonicalRequiredString(
      object['reference'],
      '$path.reference',
    );
    final displayName = _requireCanonicalRequiredString(
      object['displayName'],
      '$path.displayName',
    );
    return DownloadDestination(reference: reference, displayName: displayName);
  }

  static DownloadCapabilitySnapshot? _decodeCapabilitySnapshot(
    Object? value,
    String path,
  ) {
    if (value == null) return null;
    final object = _requireObject(value, path, _capabilitySnapshotKeys);
    return DownloadCapabilitySnapshot(
      canPause: _requireBool(object['canPause'], '$path.canPause'),
      canResume: _requireBool(object['canResume'], '$path.canResume'),
      supportsRangeRequests: _requireBool(
        object['supportsRangeRequests'],
        '$path.supportsRangeRequests',
      ),
    );
  }

  static DownloadFailure? _decodeFailure(Object? value, String path) {
    if (value == null) return null;
    final object = _requireObject(value, path, _failureKeys);
    final code = _requireCanonicalRequiredString(object['code'], '$path.code');
    final message = _requireCanonicalRequiredString(
      object['message'],
      '$path.message',
    );
    final isRetryable = _requireBool(
      object['isRetryable'],
      '$path.isRetryable',
    );
    final httpStatusCode = _readOptionalHttpStatusCode(
      object['httpStatusCode'],
      '$path.httpStatusCode',
    );
    return DownloadFailure(
      code: code,
      message: message,
      isRetryable: isRetryable,
      httpStatusCode: httpStatusCode,
    );
  }

  static Map<String, Object?> _requireObject(
    Object? value,
    String path,
    Set<String> expectedKeys,
  ) {
    if (value is! Map) {
      throw FormatException('$path must be a JSON object.');
    }
    final object = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) {
        throw FormatException('$path must contain only string keys.');
      }
      object[key] = entry.value;
    }
    for (final key in object.keys) {
      if (!expectedKeys.contains(key)) {
        throw FormatException('$path contains unknown key "$key".');
      }
    }
    for (final key in expectedKeys) {
      if (!object.containsKey(key)) {
        throw FormatException('$path is missing required key "$key".');
      }
    }
    return object;
  }

  static List<Object?> _requireArray(Object? value, String path) {
    if (value is! List) {
      throw FormatException('$path must be a JSON array.');
    }
    final result = <Object?>[];
    for (final item in value) {
      result.add(item);
    }
    return result;
  }

  static String _requireString(Object? value, String path) {
    if (value is! String) {
      throw FormatException('$path must be a JSON string.');
    }
    return value;
  }

  static bool _requireBool(Object? value, String path) {
    if (value is! bool) {
      throw FormatException('$path must be a JSON boolean.');
    }
    return value;
  }

  static String _requireCanonicalRequiredString(Object? value, String path) {
    final text = _requireString(value, path);
    if (text.isEmpty || text != text.trim()) {
      throw FormatException('$path must be a non-empty trimmed string.');
    }
    return text;
  }

  static String? _readOptionalTitle(Object? value, String path) {
    if (value == null) return null;
    final text = _requireString(value, path);
    if (!_isValidCanonicalTitle(text)) {
      throw FormatException(
        '$path must be null or a non-empty trimmed string.',
      );
    }
    return text;
  }

  static String? _readOptionalFileName(Object? value, String path) {
    if (value == null) return null;
    final text = _requireString(value, path);
    if (!_isValidCanonicalFileName(text)) {
      throw FormatException(
        '$path must be null or a plain trimmed file name without path '
        'separators.',
      );
    }
    return text;
  }

  static int _readNonNegativeSafeInteger(Object? value, String path) {
    if (value is! int) {
      throw FormatException('$path must be a JSON integer.');
    }
    if (value < 0 || value > DownloadNumericLimits.maxSafeInteger) {
      throw FormatException(
        '$path must be between 0 and ${DownloadNumericLimits.maxSafeInteger}.',
      );
    }
    return value;
  }

  static int? _readOptionalHttpStatusCode(Object? value, String path) {
    if (value == null) return null;
    if (value is! int) {
      throw FormatException('$path must be a JSON integer or null.');
    }
    if (value < 100 || value > 599) {
      throw FormatException('$path must be between 100 and 599.');
    }
    return value;
  }

  static DateTime _readTimestamp(Object? value, String path) {
    final text = _requireString(value, path);
    return CanonicalUtcTimestamp.parseUtc(text);
  }

  static DownloadStatus _readDownloadStatus(Object? value, String path) {
    final name = _requireString(value, path);
    for (final status in DownloadStatus.values) {
      if (status.name == name) return status;
    }
    throw FormatException('$path is not a valid DownloadStatus name.');
  }

  static DownloadPhase? _readOptionalDownloadPhase(Object? value, String path) {
    if (value == null) return null;
    final name = _requireString(value, path);
    for (final phase in DownloadPhase.values) {
      if (phase.name == name) return phase;
    }
    throw FormatException('$path is not a valid DownloadPhase name.');
  }

  static String _requireSourceUrlReference(Object? value, String path) {
    final reference = _requireString(value, path);
    if (reference.length != 32) {
      throw FormatException(
        '$path must be exactly 32 lowercase hexadecimal characters.',
      );
    }
    for (final codeUnit in reference.codeUnits) {
      final isDigit = codeUnit >= 0x30 && codeUnit <= 0x39;
      final isLowercaseHexLetter = codeUnit >= 0x61 && codeUnit <= 0x66;
      if (!isDigit && !isLowercaseHexLetter) {
        throw FormatException(
          '$path must be exactly 32 lowercase hexadecimal characters.',
        );
      }
    }
    return reference;
  }

  static String _requireCanonicalByteCounter(Object? value, String path) {
    final text = _requireString(value, path);
    if (text.isEmpty) {
      throw FormatException(
        '$path must be a canonical unsigned decimal string.',
      );
    }
    if (text == '0') return text;
    if (text.codeUnitAt(0) == 0x30) {
      throw FormatException('$path must not contain leading zeros.');
    }

    var result = 0;
    for (final codeUnit in text.codeUnits) {
      if (codeUnit < 0x30 || codeUnit > 0x39) {
        throw FormatException(
          '$path must be a canonical unsigned decimal string.',
        );
      }
      final digit = codeUnit - 0x30;
      if (result > (DownloadNumericLimits.maxSafeInteger - digit) ~/ 10) {
        throw FormatException(
          '$path must not exceed ${DownloadNumericLimits.maxSafeInteger}.',
        );
      }
      result = result * 10 + digit;
    }
    return text;
  }

  static bool _isValidCanonicalTitle(String? value) {
    if (value == null) return true;
    return value.isNotEmpty && value == value.trim();
  }

  static bool _isValidCanonicalFileName(String? value) {
    if (!_isValidCanonicalTitle(value)) return false;
    if (value == null) return true;
    return value != '.' &&
        value != '..' &&
        !value.contains('/') &&
        !value.contains(r'\') &&
        !_controlCharacters.hasMatch(value);
  }
}
