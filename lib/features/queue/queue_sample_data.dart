/// Presentation-only queue examples matching the approved Stitch screen.
abstract final class QueueSampleData {
  static const maxConcurrentDownloads = 2;

  static const items = [
    QueueItemData(
      id: 'dolomites',
      title: 'Dolomites Dawn (4K)',
      source: 'Vimeo',
      destination: '/Movies/Downly',
      format: 'MKV · 2160p · AV1',
      estimatedSize: '1.42 GB',
      sizeInGigabytes: 1.42,
      priority: QueuePriority.high,
      thumbnailAsset: 'assets/images/dolomites-dawn.jpg',
    ),
    QueueItemData(
      id: 'blender',
      title: 'Blender 4.3 Geometry Nodes',
      source: 'YouTube',
      destination: '/Movies/Downly',
      format: 'MP4 · 1080p · H.264',
      estimatedSize: '1.80 GB',
      sizeInGigabytes: 1.80,
      priority: QueuePriority.normal,
      thumbnailAsset: 'assets/images/blender-geometry.jpg',
    ),
    QueueItemData(
      id: 'rust',
      title: 'Rust Async Internals',
      source: 'PeerTube',
      destination: '/Movies/Downly',
      format: 'MP4 · 1080p · VP9',
      estimatedSize: '900 MB',
      sizeInGigabytes: .90,
      priority: QueuePriority.normal,
      thumbnailAsset: 'assets/images/flutter-impeller.jpg',
    ),
  ];

  /// Mobile-only sample queue matching the approved Mobile — Queue screen.
  /// Desktop continues to use [items] unchanged.
  static const mobileItems = [
    QueueItemData(
      id: 'mobile-dolomites',
      title: 'Dolomites Dawn (4K HDR)',
      source: 'Vimeo',
      destination: '/Movies/Downly',
      format: 'MKV · 2160p',
      estimatedSize: '1.42 GB',
      sizeInGigabytes: 1.42,
      priority: QueuePriority.high,
      thumbnailAsset: 'assets/images/dolomites-dawn.jpg',
    ),
    QueueItemData(
      id: 'mobile-ambient-synthwave',
      title: 'Ambient Synthwave Mix',
      source: 'SoundCloud',
      destination: '/Music/Downly',
      format: 'MP3 · 320 kbps',
      estimatedSize: '94 MB',
      sizeInGigabytes: .094,
      priority: QueuePriority.normal,
      thumbnailAsset: 'assets/images/lofi-beats.jpg',
    ),
  ];
}

enum QueuePriority { high, normal }

enum QueueItemSampleStatus { pending, downloading, paused }

enum QueueStateView { pending, paused, empty }

class QueueItemData {
  const QueueItemData({
    required this.id,
    required this.title,
    required this.source,
    required this.destination,
    required this.format,
    required this.estimatedSize,
    required this.sizeInGigabytes,
    required this.priority,
    required this.thumbnailAsset,
    this.status = QueueItemSampleStatus.pending,
    this.progress = 0,
  });

  final String id;
  final String title;
  final String source;
  final String destination;
  final String format;
  final String estimatedSize;
  final double sizeInGigabytes;
  final QueuePriority priority;
  final String thumbnailAsset;
  final QueueItemSampleStatus status;
  final double progress;

  QueueItemData copyWith({QueueItemSampleStatus? status, double? progress}) =>
      QueueItemData(
        id: id,
        title: title,
        source: source,
        destination: destination,
        format: format,
        estimatedSize: estimatedSize,
        sizeInGigabytes: sizeInGigabytes,
        priority: priority,
        thumbnailAsset: thumbnailAsset,
        status: status ?? this.status,
        progress: progress ?? this.progress,
      );
}
