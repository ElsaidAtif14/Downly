/// Static presentation content matching the approved Stitch Dashboard.
/// Keep this separate from future download and persistence logic.
abstract final class DashboardSampleData {
  static const initialUrl = 'https://vimeo.com/89421034';

  static const metrics = [
    DashboardMetricData(
      label: 'Active downloads',
      value: '18.4',
      unit: 'MB/s',
      detail: '2 running',
      iconName: 'downloading',
    ),
    DashboardMetricData(
      label: 'Completed today',
      value: '14 files',
      detail: '3.8 GB',
      iconName: 'task_alt',
    ),
    DashboardMetricData(
      label: 'Total downloaded',
      value: '48.2 GB',
      detail: '126 items',
      iconName: 'storage',
    ),
  ];

  static const activeDownloads = [
    DashboardDownloadData(
      title: 'Flutter 3.24 Impeller Deep Dive',
      subtitle: 'MP4 · 1080p 60fps · VP9',
      thumbnailAsset: 'assets/images/flutter-impeller.jpg',
      progress: 0.64,
      amount: '312 MB / 486 MB',
      telemetry: '11.2 MB/s · 00:15 left',
    ),
    DashboardDownloadData(
      title: 'Blender 4.3 Geometry Nodes',
      subtitle: 'MKV · 4K 2160p · AV1',
      thumbnailAsset: 'assets/images/blender-geometry.jpg',
      progress: 0.38,
      amount: '684 MB / 1.80 GB',
      telemetry: '7.2 MB/s · 02:38 left',
    ),
  ];

  static const recentActivity = [
    DashboardRecentData(
      title: 'Lofi Beats for Late Night Coding',
      subtitle: 'Audio Only · MP3 320kbps · Saved 14m ago',
      detail: '128 MB',
      thumbnailAsset: 'assets/images/lofi-beats.jpg',
    ),
    DashboardRecentData(
      title: 'Dolomites Dawn — Alpine Documentary',
      subtitle: 'MP4 · 1080p · H.264 · Saved 1h ago',
      detail: '642 MB',
      thumbnailAsset: 'assets/images/dolomites-dawn.jpg',
    ),
  ];

  /// The compact labels used by the approved Mobile Home activity rows.
  static const mobileRecentActivity = [
    DashboardRecentData(
      title: 'Lofi Beats Coding',
      subtitle: 'MP3 320k · 128 MB',
      detail: '128 MB',
      thumbnailAsset: 'assets/images/lofi-beats.jpg',
    ),
    DashboardRecentData(
      title: 'Dolomites Dawn (4K)',
      subtitle: 'MKV 2160p · 1.42 GB',
      detail: '1.42 GB',
      thumbnailAsset: 'assets/images/dolomites-dawn.jpg',
    ),
  ];
}

class DashboardMetricData {
  const DashboardMetricData({
    required this.label,
    required this.value,
    required this.detail,
    required this.iconName,
    this.unit,
  });

  final String label;
  final String value;
  final String detail;
  final String iconName;
  final String? unit;
}

class DashboardDownloadData {
  const DashboardDownloadData({
    required this.title,
    required this.subtitle,
    required this.thumbnailAsset,
    required this.progress,
    required this.amount,
    required this.telemetry,
  });

  final String title;
  final String subtitle;
  final String thumbnailAsset;
  final double progress;
  final String amount;
  final String telemetry;
}

class DashboardRecentData {
  const DashboardRecentData({
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.thumbnailAsset,
  });

  final String title;
  final String subtitle;
  final String detail;
  final String thumbnailAsset;
}
