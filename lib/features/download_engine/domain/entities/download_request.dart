import '../values/direct_http_url.dart';
import 'download_destination.dart';

/// A validated request to download one direct HTTP(S) resource.
///
/// Requests never carry authentication headers, cookies, or other secrets.
/// Embedded URL credentials are rejected; sensitive request headers must not
/// be persisted inside a download task.
class DownloadRequest {
  factory DownloadRequest({
    required Uri sourceUri,
    required DownloadDestination destination,
    String? title,
    String? fileName,
  }) {
    final validUri = DirectHttpUrl.validate(sourceUri);
    return DownloadRequest._(
      sourceUri: validUri,
      destination: destination,
      title: _normalizeOptionalTitle(title),
      fileName: _normalizeOptionalFileName(fileName),
    );
  }

  /// Parses and validates [sourceUrl] before creating a request.
  factory DownloadRequest.fromUrl(
    String sourceUrl, {
    required DownloadDestination destination,
    String? title,
    String? fileName,
  }) {
    return DownloadRequest(
      sourceUri: DirectHttpUrl.parse(sourceUrl),
      destination: destination,
      title: title,
      fileName: fileName,
    );
  }

  const DownloadRequest._({
    required this.sourceUri,
    required this.destination,
    this.title,
    this.fileName,
  });

  /// Validated direct HTTP(S) source URL.
  final Uri sourceUri;

  /// Opaque destination where the completed file should be published.
  final DownloadDestination destination;

  /// Optional user-facing title.
  final String? title;

  /// Optional suggested file name, without path separators.
  final String? fileName;

  static final RegExp _controlCharacters = RegExp(r'[\x00-\x1F\x7F]');

  static String? _normalizeOptionalTitle(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, 'title', 'must not be empty');
    }
    return trimmed;
  }

  static String? _normalizeOptionalFileName(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, 'fileName', 'must not be empty');
    }
    if (trimmed == '.' ||
        trimmed == '..' ||
        trimmed.contains('/') ||
        trimmed.contains(r'\') ||
        _controlCharacters.hasMatch(trimmed)) {
      throw ArgumentError.value(
        value,
        'fileName',
        'must be a plain file name without path separators',
      );
    }
    return trimmed;
  }

  @override
  bool operator ==(Object other) =>
      other is DownloadRequest &&
      other.sourceUri == sourceUri &&
      other.destination == destination &&
      other.title == title &&
      other.fileName == fileName;

  @override
  int get hashCode => Object.hash(sourceUri, destination, title, fileName);

  @override
  String toString() =>
      'DownloadRequest(destination: $destination, title: $title, '
      'fileName: $fileName)';
}
