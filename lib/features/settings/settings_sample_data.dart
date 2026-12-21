/// Display defaults for the Settings screen. Values are not persisted or
/// applied to a download engine in this phase.
abstract final class SettingsSampleData {
  static const languages = ['English (US)', 'German', 'French', 'Japanese'];
  static const qualities = [
    'Best available (Up to 4K)',
    '1080p Full HD',
    '720p HD',
  ];
  static const videoFormats = [
    'MP4 (H.264 / AAC)',
    'MKV (VP9 / Opus)',
    'WebM (AV1)',
  ];
  static const audioFormats = [
    'MP3 (320 kbps)',
    'M4A (AAC 256 kbps)',
    'FLAC (Lossless)',
  ];
  static const concurrency = [
    '1 task at a time',
    '2 simultaneous tasks',
    '4 simultaneous tasks',
  ];
  static const audioLanguages = ['Original track', 'English', 'Spanish'];
  static const subtitleLanguages = [
    'English (.srt / .vtt)',
    'Auto-detect',
    'None',
  ];
  static const retries = [
    '3 retries · 30s socket timeout',
    '5 retries · 60s socket timeout',
    'Unlimited retries',
  ];
  static const downloadDirectory = '/home/alex/Movies/Downly';
  static const cacheDirectory = '/tmp/downly-cache · 184 MB used';
  static const appVersion = 'Downly Desktop v2.4.0';
}
