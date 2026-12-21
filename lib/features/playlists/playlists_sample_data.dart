/// Local presentation data for the approved Desktop Playlists screen.
abstract final class PlaylistsSampleData {
  static const playlistTitle = 'Flutter & Dart Graphics Engineering';
  static const creator = '@flutterdev';
  static const videoCount = 12;
  static const totalSize = '4.86 GB';
  static const initiallySelected = {
    'video-01',
    'video-02',
    'video-03',
    'video-04',
  };

  static const videos = <PlaylistVideoData>[
    PlaylistVideoData(
      id: 'video-01',
      title: 'Impeller Rendering Pipeline Overview',
      duration: '18:42',
      formats: ['1080p MP4', '2160p MKV', 'Audio MP3'],
      size: '486 MB',
      thumbnail: 'assets/images/flutter-impeller.jpg',
    ),
    PlaylistVideoData(
      id: 'video-02',
      title: 'Custom Fragment Shaders in Dart',
      duration: '24:15',
      formats: ['1080p MP4', '2160p MKV', 'Audio MP3'],
      size: '612 MB',
      thumbnail: 'assets/images/flutter-impeller.jpg',
    ),
    PlaylistVideoData(
      id: 'video-03',
      title: 'Metal & Vulkan Backend Tuning',
      duration: '15:08',
      formats: ['1080p MP4', '720p MP4', 'Audio MP3'],
      size: '354 MB',
      thumbnail: 'assets/images/dolomites-dawn.jpg',
    ),
    PlaylistVideoData(
      id: 'video-04',
      title: 'Graphics Team Q&A Roundtable',
      duration: '41:10',
      formats: ['Audio MP3', '720p MP4', '1080p MP4'],
      size: '128 MB',
      thumbnail: 'assets/images/lofi-beats.jpg',
    ),
    PlaylistVideoData(
      id: 'video-05',
      title: 'Internal Benchmark Livestream',
      duration: 'Unavailable',
      formats: [],
      size: '—',
      thumbnail: 'assets/images/blender-geometry.jpg',
      unavailableReason: 'Private',
    ),
    PlaylistVideoData(
      id: 'video-06',
      title: 'Building Custom Render Objects',
      duration: '32:06',
      formats: ['1080p MP4', 'Audio MP3'],
      size: '600 MB',
      thumbnail: 'assets/images/flutter-impeller.jpg',
    ),
    PlaylistVideoData(
      id: 'video-07',
      title: 'A Practical Guide to Shader Warmup',
      duration: '12:54',
      formats: ['1080p MP4', '720p MP4', 'Audio MP3'],
      size: '250 MB',
      thumbnail: 'assets/images/dolomites-dawn.jpg',
    ),
    PlaylistVideoData(
      id: 'video-08',
      title: 'Dart UI Performance Deep Dive',
      duration: '27:33',
      formats: ['1080p MP4', 'Audio MP3'],
      size: '500 MB',
      thumbnail: 'assets/images/flutter-impeller.jpg',
    ),
    PlaylistVideoData(
      id: 'video-09',
      title: 'Rendering on Low Power Devices',
      duration: '19:20',
      formats: ['1080p MP4', '720p MP4'],
      size: '370 MB',
      thumbnail: 'assets/images/blender-geometry.jpg',
    ),
    PlaylistVideoData(
      id: 'video-10',
      title: 'Frame Scheduling Explained',
      duration: '21:47',
      formats: ['1080p MP4', 'Audio MP3'],
      size: '450 MB',
      thumbnail: 'assets/images/lofi-beats.jpg',
    ),
    PlaylistVideoData(
      id: 'video-11',
      title: 'Cross Platform GPU Profiling',
      duration: '16:02',
      formats: ['1080p MP4', '720p MP4', 'Audio MP3'],
      size: '350 MB',
      thumbnail: 'assets/images/dolomites-dawn.jpg',
    ),
    PlaylistVideoData(
      id: 'video-12',
      title: 'Future of Flutter Graphics',
      duration: '29:18',
      formats: ['1080p MP4', '2160p MKV', 'Audio MP3'],
      size: '760 MB',
      thumbnail: 'assets/images/flutter-impeller.jpg',
    ),
  ];
}

class PlaylistVideoData {
  const PlaylistVideoData({
    required this.id,
    required this.title,
    required this.duration,
    required this.formats,
    required this.size,
    required this.thumbnail,
    this.unavailableReason,
  });

  final String id;
  final String title;
  final String duration;
  final List<String> formats;
  final String size;
  final String thumbnail;
  final String? unavailableReason;

  bool get isAvailable => unavailableReason == null;
}
