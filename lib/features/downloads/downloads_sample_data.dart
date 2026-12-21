/// Static examples for the Desktop Downloads screen.
abstract final class DownloadsSampleData {
  static const summary =
      '2 active · 1 paused · 1 waiting · 1 completed · 1 failed';
  static const totalCount = 6;

  static const filters = [
    DownloadFilterData(label: 'All', count: 6, status: null),
    DownloadFilterData(
      label: 'Downloading',
      count: 2,
      status: DownloadStatus.downloading,
    ),
    DownloadFilterData(
      label: 'Paused',
      count: 1,
      status: DownloadStatus.paused,
    ),
    DownloadFilterData(
      label: 'Completed',
      count: 1,
      status: DownloadStatus.completed,
    ),
    DownloadFilterData(
      label: 'Failed',
      count: 1,
      status: DownloadStatus.failed,
    ),
  ];

  static const items = [
    DownloadItemData(
      title: 'Flutter Impeller Deep Dive',
      thumbnailAsset: 'assets/images/flutter-impeller.jpg',
      amount: '312 MB / 486 MB',
      format: 'MP4 · 1080p',
      progress: .64,
      telemetry: '11.2 MB/s · 00:15',
      status: DownloadStatus.downloading,
    ),
    DownloadItemData(
      title: 'Blender Geometry Nodes',
      thumbnailAsset: 'assets/images/blender-geometry.jpg',
      amount: '684 MB / 1.80 GB',
      format: 'MKV · 2160p',
      progress: .38,
      telemetry: '—',
      status: DownloadStatus.paused,
    ),
    DownloadItemData(
      title: 'Dolomites Dawn (4K)',
      thumbnailAsset: 'assets/images/dolomites-dawn.jpg',
      amount: '0 MB / 1.42 GB',
      format: 'MKV · 2160p',
      progress: 0,
      telemetry: 'Queued #1',
      status: DownloadStatus.waiting,
    ),
    DownloadItemData(
      title: 'Lofi Beats Coding',
      thumbnailAsset: 'assets/images/lofi-beats.jpg',
      amount: '128 MB / 128 MB',
      format: 'MP3 · 320k',
      progress: 1,
      telemetry: 'Done',
      status: DownloadStatus.completed,
    ),
    DownloadItemData(
      title: 'Rust Async Internals',
      thumbnailAsset: 'assets/images/flutter-impeller.jpg',
      amount: 'Timeout at 42%',
      format: 'MP4 · 720p',
      progress: .42,
      telemetry: '—',
      status: DownloadStatus.failed,
    ),
  ];
}

enum DownloadStatus { downloading, paused, waiting, completed, failed }

class DownloadFilterData {
  const DownloadFilterData({
    required this.label,
    required this.count,
    required this.status,
  });

  final String label;
  final int count;
  final DownloadStatus? status;
}

class DownloadItemData {
  const DownloadItemData({
    required this.title,
    required this.thumbnailAsset,
    required this.amount,
    required this.format,
    required this.progress,
    required this.telemetry,
    required this.status,
  });

  final String title;
  final String thumbnailAsset;
  final String amount;
  final String format;
  final double progress;
  final String telemetry;
  final DownloadStatus status;
}
