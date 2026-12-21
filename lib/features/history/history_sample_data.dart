/// Local presentation records for the approved Desktop History screen.
abstract final class HistorySampleData {
  static const initialEntryCount = 126;
  static const initialTotalGigabytes = 48.2;

  static const records = [
    HistoryRecordData(
      title: 'Lofi Beats Coding',
      source: 'Bandcamp',
      format: 'MP3 · 320k',
      size: '128 MB',
      sizeInGigabytes: .128,
      dateLabel: 'Today, 07:12',
      daysAgo: 0,
      status: HistoryStatus.completed,
      mediaType: HistoryMediaType.audio,
      thumbnailAsset: 'assets/images/lofi-beats.jpg',
    ),
    HistoryRecordData(
      title: 'Dolomites Dawn (4K)',
      source: 'Vimeo',
      format: 'MKV · 2160p',
      size: '1.42 GB',
      sizeInGigabytes: 1.42,
      dateLabel: 'Today, 06:28',
      daysAgo: 0,
      status: HistoryStatus.completed,
      mediaType: HistoryMediaType.video,
      thumbnailAsset: 'assets/images/dolomites-dawn.jpg',
    ),
    HistoryRecordData(
      title: 'Flutter Shader Workshop',
      source: 'YouTube',
      format: 'MP4 · 1080p',
      size: '2.14 GB',
      sizeInGigabytes: 2.14,
      dateLabel: 'Yesterday',
      daysAgo: 1,
      status: HistoryStatus.completed,
      mediaType: HistoryMediaType.playlist,
      thumbnailAsset: 'assets/images/flutter-impeller.jpg',
    ),
    HistoryRecordData(
      title: 'Rust Async Internals',
      source: 'PeerTube',
      format: 'MP4 · 720p',
      size: '340 MB',
      sizeInGigabytes: .340,
      dateLabel: 'Dec 5, 2026',
      daysAgo: 5,
      status: HistoryStatus.failed,
      mediaType: HistoryMediaType.video,
      thumbnailAsset: 'assets/images/flutter-impeller.jpg',
    ),
    HistoryRecordData(
      title: 'Blender 4.3 Geometry Nodes',
      source: 'YouTube',
      format: 'MKV · 2160p',
      size: '1.80 GB',
      sizeInGigabytes: 1.80,
      dateLabel: 'Dec 4, 2026',
      daysAgo: 6,
      status: HistoryStatus.cancelled,
      mediaType: HistoryMediaType.video,
      thumbnailAsset: 'assets/images/blender-geometry.jpg',
    ),
  ];
}

enum HistoryStatus { completed, failed, cancelled }

enum HistoryMediaType { video, audio, playlist }

enum HistoryDateRange { last7Days, last30Days, allTime }

class HistoryRecordData {
  const HistoryRecordData({
    required this.title,
    required this.source,
    required this.format,
    required this.size,
    required this.sizeInGigabytes,
    required this.dateLabel,
    required this.daysAgo,
    required this.status,
    required this.mediaType,
    required this.thumbnailAsset,
  });

  final String title;
  final String source;
  final String format;
  final String size;
  final double sizeInGigabytes;
  final String dateLabel;
  final int daysAgo;
  final HistoryStatus status;
  final HistoryMediaType mediaType;
  final String thumbnailAsset;
}
