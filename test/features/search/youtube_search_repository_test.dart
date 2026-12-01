import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rzx_music/features/search/data/youtube_search_repository.dart';

void main() {
  group('YouTubeSearchRepository', () {
    test('uses the production Cloudflare Worker by default', () async {
      Uri? requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(jsonEncode({'items': []}), 200);
      });
      final repository = YouTubeSearchRepository(client: client);

      await repository.search('Imagine Dragons');

      expect(
        requestedUri?.origin,
        'https://rzx-music.paingkyawthu512.workers.dev',
      );
      expect(requestedUri?.path, '/api/youtube/search');
      expect(requestedUri?.queryParameters['query'], 'Imagine Dragons');
      client.close();
    });

    test('requests normalized search results from the backend', () async {
      Uri? requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'items': [
              {
                'videoId': 'abc123',
                'title': 'Test song',
                'channelTitle': 'Test artist',
                'thumbnailUrl': 'https://example.com/thumb.jpg',
                'publishedAt': '2026-01-01T00:00:00Z',
              }
            ],
            'nextPageToken': null,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final repository = YouTubeSearchRepository(
        client: client,
        baseUrl: 'https://api.example.com',
      );

      final results = await repository.search('  test song  ');

      expect(requestedUri?.path, '/api/youtube/search');
      expect(requestedUri?.queryParameters['query'], 'test song');
      expect(results, hasLength(1));
      expect(results.first.videoId, 'abc123');
      client.close();
    });

    test('rejects non-HTTPS backend URLs before making a request', () async {
      var requestCount = 0;
      final client = MockClient((request) async {
        requestCount++;
        return http.Response(jsonEncode({'items': []}), 200);
      });
      final repository = YouTubeSearchRepository(
        client: client,
        baseUrl: 'http://api.example.com',
      );

      await expectLater(
        repository.search('test'),
        throwsA(isA<YouTubeSearchException>()),
      );
      expect(requestCount, 0);
      client.close();
    });

    test('returns a clear error when the backend is not configured', () async {
      final client = MockClient(
        (request) async => http.Response('', 200),
      );
      final repository = YouTubeSearchRepository(
        client: client,
        baseUrl: '',
      );

      await expectLater(
        repository.search('test'),
        throwsA(isA<YouTubeSearchException>()),
      );
      client.close();
    });

    test('handles server errors without exposing response details', () async {
      final client = MockClient(
        (request) async => http.Response('private server detail', 500),
      );
      final repository = YouTubeSearchRepository(
        client: client,
        baseUrl: 'https://api.example.com',
      );

      await expectLater(
        repository.search('test'),
        throwsA(isA<YouTubeSearchException>()),
      );
      client.close();
    });
  });
}
