import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/youtube_video.dart';

class YouTubeSearchException implements Exception {
  const YouTubeSearchException(this.message);

  final String message;

  @override
  String toString() => message;
}

class YouTubeSearchRepository {
  YouTubeSearchRepository({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ??
            const String.fromEnvironment(
              'RZX_API_BASE_URL',
              defaultValue: 'https://rzx-music.paingkyawthu512.workers.dev',
            );

  final http.Client _client;
  final String _baseUrl;

  Future<List<YouTubeVideo>> search(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return const [];
    }
    if (_baseUrl.isEmpty) {
      throw const YouTubeSearchException(
        'Search server is not configured yet. Please try again later.',
      );
    }

    final baseUri = Uri.tryParse(_baseUrl);
    if (baseUri == null ||
        baseUri.scheme != 'https' ||
        baseUri.host.isEmpty ||
        baseUri.userInfo.isNotEmpty ||
        baseUri.hasQuery ||
        baseUri.hasFragment) {
      throw const YouTubeSearchException(
        'Search server configuration is invalid. HTTPS is required.',
      );
    }

    final endpoint = baseUri.resolve('/api/youtube/search').replace(
      queryParameters: {'query': trimmedQuery},
    );

    try {
      final response = await _client
          .get(endpoint, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 429) {
        throw const YouTubeSearchException(
          'Too many searches. Please wait a moment and try again.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const YouTubeSearchException(
          'Could not load search results. Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['items'] is! List) {
        throw const FormatException('Invalid search response.');
      }

      return (decoded['items'] as List)
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Invalid search result item.');
            }
            return YouTubeVideo.fromJson(item);
          })
          .toList(growable: false);
    } on YouTubeSearchException {
      rethrow;
    } on FormatException {
      throw const YouTubeSearchException(
        'The search server returned an invalid response.',
      );
    } catch (_) {
      throw const YouTubeSearchException(
        'Network error. Check your connection and try again.',
      );
    }
  }

  void close() => _client.close();
}
