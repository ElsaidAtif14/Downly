/// Presentation-only details for the approved Desktop Media Details screen.
abstract final class MediaDetailsSampleData {
  static const url = 'https://vimeo.com/89421034';
  static const title = 'Dolomites Dawn — 4K HDR Alpine Documentary';
  static const creator = 'Alpine Cinema';
  static const source = 'Vimeo';
  static const duration = '24:18';
  static const quality = '2160p · 60fps';
  static const thumbnailAsset = 'assets/images/dolomites-dawn.jpg';
  static const destination = '/home/alex/Videos/Downly';
  static const mobileDestination = '/Movies/Downly';
  static const estimatedSize = '1.42 GB';
  static const filenameTemplate = '%(title)s [%(resolution)s].%(ext)s';

  static const mobileQualityPresets = ['Best 4K', '1080p HD', 'Audio Only'];
  static const mobileVideoFormats = [
    'MKV · AV1 · 60fps',
    'MP4 · H.264 · 30fps',
    'WebM · VP9 · 60fps',
  ];
  static const mobileAudioTracks = [
    'English · Opus 160 kbps',
    'English · AAC 256 kbps',
  ];
  static const mobileSubtitleOptions = [
    'English (SRT)',
    'German (VTT)',
    'No subtitles',
  ];

  static const presets = [
    'Best Quality (4K)',
    '1080p',
    '720p',
    '480p',
    'Smallest File',
    'Audio Only',
  ];
  static const resolutions = [
    '3840×2160 (4K UHD)',
    '1920×1080 (Full HD)',
    '1280×720 (HD)',
    '854×480 (SD)',
  ];
  static const codecs = [
    'AV1 (av01.0.12M.10)',
    'VP9 (vp09.00.51.08)',
    'H.264 (avc1.640033)',
  ];
  static const frameRates = ['60 fps', '30 fps'];
  static const audioTracks = [
    'English · Opus 160 kbps',
    'English · AAC 256 kbps',
  ];
  static const containers = ['MKV (Matroska)', 'MP4', 'WebM'];
  static const audioFormats = ['Opus (Original)', 'AAC', 'FLAC'];
}

enum MediaDetailsState { ready, loading, unavailable, error }
