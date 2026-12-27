import 'package:downly/features/download_engine/domain/entities/download_request.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/download_engine_fixtures.dart';

void main() {
  group('DownloadRequest', () {
    test('accepts direct http and https URLs with query parameters', () {
      final http = DownloadRequest.fromUrl(
        'http://example.com/file.bin',
        destination: testDestination(),
      );
      expect(http.sourceUri.scheme, 'http');
      expect(http.sourceUri.host, 'example.com');

      final https = DownloadRequest.fromUrl(
        '  https://cdn.example.com/media/clip.mp4?version=2  ',
        destination: testDestination(),
        title: '  Clip  ',
        fileName: ' clip.mp4 ',
      );
      expect(
        https.sourceUri,
        Uri.parse('https://cdn.example.com/media/clip.mp4?version=2'),
      );
      expect(https.title, 'Clip');
      expect(https.fileName, 'clip.mp4');
    });

    test('rejects unsupported URL schemes', () {
      for (final url in [
        'ftp://example.com/file.mp4',
        'file:///tmp/file.mp4',
        'javascript:alert(1)',
        'data:text/plain,hello',
        'mailto:user@example.com',
        's3://bucket/key.mp4',
      ]) {
        expect(
          () => DownloadRequest.fromUrl(url, destination: testDestination()),
          throwsFormatException,
          reason: url,
        );
      }
    });

    test(
      'rejects malformed URLs, missing hosts, whitespace, and credentials',
      () {
        for (final url in [
          '',
          '   ',
          'not a url',
          '/relative/file.mp4',
          '//example.com/file.mp4',
          'https://',
          'https:///path.mp4',
          'https://exa mple.com/file.mp4',
          'https://example.com/file\nname.mp4',
          'https://user:secret@example.com/file.mp4',
          'https://user@example.com/file.mp4',
          'http://[::1',
        ]) {
          expect(
            () => DownloadRequest.fromUrl(url, destination: testDestination()),
            throwsFormatException,
            reason: url,
          );
        }
      },
    );

    test('validates already parsed URIs through the main constructor', () {
      expect(
        () => DownloadRequest(
          sourceUri: Uri.parse('ftp://example.com/file.mp4'),
          destination: testDestination(),
        ),
        throwsFormatException,
      );
      expect(
        () => DownloadRequest(
          sourceUri: Uri.parse('https://user:pass@example.com/file.mp4'),
          destination: testDestination(),
        ),
        throwsFormatException,
      );
    });

    test('rejects unsafe or empty suggested file names', () {
      for (final fileName in [
        '',
        '   ',
        '.',
        '..',
        '../escape.mp4',
        'folder/file.mp4',
        r'folder\file.mp4',
        'bad\u0000name.mp4',
      ]) {
        expect(
          () => DownloadRequest.fromUrl(
            'https://example.com/file.mp4',
            destination: testDestination(),
            fileName: fileName,
          ),
          throwsArgumentError,
          reason: fileName,
        );
      }
    });

    test('rejects blank optional titles', () {
      expect(
        () => DownloadRequest.fromUrl(
          'https://example.com/file.mp4',
          destination: testDestination(),
          title: '   ',
        ),
        throwsArgumentError,
      );
    });

    test('accepts explicit ports from 1 through 65535 and omitted ports', () {
      for (final url in [
        'https://example.com/file.mp4',
        'http://example.com/file.mp4',
        'http://example.com:1/file.mp4',
        'https://example.com:80/file.mp4',
        'https://example.com:443/file.mp4',
        'https://example.com:65535/file.mp4',
        'https://[::1]:8443/file.mp4',
      ]) {
        final request = DownloadRequest.fromUrl(
          url,
          destination: testDestination(),
        );
        expect(request.sourceUri, Uri.parse(url), reason: url);
      }
    });

    test('rejects invalid, malformed, and nonnumeric explicit ports', () {
      for (final url in [
        'https://example.com:0/file.mp4',
        'https://example.com:65536/file.mp4',
        'https://example.com:999999999999999999999999/file.mp4',
        'https://example.com:/file.mp4',
        'https://example.com:abc/file.mp4',
        'https://example.com:+80/file.mp4',
        'https://example.com:80x/file.mp4',
        'http://[::1]:0/file.mp4',
        'http://[::1]:65536/file.mp4',
        'http://[::1]:/file.mp4',
      ]) {
        expect(
          () => DownloadRequest.fromUrl(url, destination: testDestination()),
          throwsFormatException,
          reason: url,
        );
      }
    });

    test('rejects parsed URIs with out-of-range explicit ports', () {
      for (final uri in [
        Uri.parse('https://example.com:0/file.mp4'),
        Uri.parse('https://example.com:65536/file.mp4'),
      ]) {
        expect(
          () => DownloadRequest(sourceUri: uri, destination: testDestination()),
          throwsFormatException,
          reason: uri.toString(),
        );
      }
    });

    test('accepts valid percent-encoded paths and query parameters', () {
      for (final url in [
        'https://example.com/media/my%20file%2Fclip.mp4',
        'https://example.com/file.mp4?name=caf%C3%A9&token=a%2Fb',
        'https://example.com/file.mp4#section%201',
      ]) {
        final request = DownloadRequest.fromUrl(
          url,
          destination: testDestination(),
        );
        expect(request.sourceUri, Uri.parse(url), reason: url);
      }
    });

    test('rejects malformed percent-encoding before URI normalization', () {
      for (final url in [
        'https://example.com/%zz',
        'https://example.com/%2',
        'https://example.com/%E0%A4%A',
        'https://example.com/file%zz.mp4',
        'https://example.com/file.mp4?token=%ZZ',
        'https://example.com/file.mp4#frag%2',
        'https://example.com/%%20',
      ]) {
        expect(
          () => DownloadRequest.fromUrl(url, destination: testDestination()),
          throwsFormatException,
          reason: url,
        );
      }
    });

    test('does not expose source URLs or signed secrets in toString', () {
      const signedUrl = 'https://cdn.example.com/file.mp4?sig=SECRET_TOKEN';
      final request = DownloadRequest.fromUrl(
        signedUrl,
        destination: testDestination(),
        title: 'Clip',
        fileName: 'clip.mp4',
      );
      final text = request.toString();

      expect(text, isNot(contains('SECRET_TOKEN')));
      expect(text, isNot(contains('sig=')));
      expect(text, isNot(contains(signedUrl)));
      expect(text, isNot(contains('cdn.example.com')));
      expect(text, isNot(contains('/file.mp4')));
      expect(text, contains('Clip'));
      expect(text, contains('clip.mp4'));

      const fragmentUrl =
          'https://cdn.example.com/file.mp4#access_token=SECRET_FRAGMENT';
      final fragmentRequest = DownloadRequest.fromUrl(
        fragmentUrl,
        destination: testDestination(),
      );
      expect(fragmentRequest.toString(), isNot(contains('SECRET_FRAGMENT')));
      expect(fragmentRequest.toString(), isNot(contains('access_token')));
    });
  });
}
