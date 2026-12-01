import 'package:flutter_test/flutter_test.dart';
import 'package:rzx_music/features/search/domain/youtube_video.dart';

void main() {
  group('YouTubeVideo.fromJson', () {
    test('parses a valid search item', () {
      final video = YouTubeVideo.fromJson({
        'videoId': 'abc123',
        'title': 'Test song',
        'channelTitle': 'Test artist',
        'thumbnailUrl': 'https://example.com/thumb.jpg',
        'publishedAt': '2026-01-01T00:00:00Z',
      });

      expect(video.videoId, 'abc123');
      expect(video.title, 'Test song');
      expect(video.channelTitle, 'Test artist');
      expect(video.thumbnailUrl, 'https://example.com/thumb.jpg');
      expect(video.publishedAt, DateTime.utc(2026, 1, 1));
    });

    test('rejects an item without a video ID', () {
      expect(
        () => YouTubeVideo.fromJson({
          'title': 'Missing ID',
          'channelTitle': 'Artist',
          'thumbnailUrl': 'https://example.com/thumb.jpg',
        }),
        throwsFormatException,
      );
    });

    test('rejects an insecure thumbnail URL', () {
      expect(
        () => YouTubeVideo.fromJson({
          'videoId': 'abc123',
          'title': 'Test song',
          'channelTitle': 'Artist',
          'thumbnailUrl': 'http://example.com/thumb.jpg',
        }),
        throwsFormatException,
      );
    });
  });
}
