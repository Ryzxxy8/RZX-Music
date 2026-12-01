import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rzx_music/features/search/data/youtube_search_repository.dart';
import 'package:rzx_music/features/search/presentation/search_screen.dart';

void main() {
  Widget buildScreen(YouTubeSearchRepository repository) {
    return MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: SearchScreen(repository: repository)),
    );
  }

  testWidgets('shows YouTube results returned by the search repository',
      (tester) async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/youtube/search');
      expect(request.url.queryParameters['query'], 'Imagine Dragons');
      return http.Response(
        jsonEncode({
          'items': [
            {
              'videoId': '7wtfhZwyrcc',
              'title': 'Imagine Dragons - Believer',
              'channelTitle': 'ImagineDragonsVEVO',
              'thumbnailUrl': 'https://example.com/believer.jpg',
              'publishedAt': '2017-03-07T14:00:00Z',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final repository = YouTubeSearchRepository(
      client: client,
      baseUrl: 'https://rzx-music.paingkyawthu512.workers.dev',
    );

    await tester.pumpWidget(buildScreen(repository));
    await tester.enterText(
      find.byType(TextField),
      'Imagine Dragons',
    );
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Imagine Dragons - Believer'), findsOneWidget);
    expect(find.text('ImagineDragonsVEVO'), findsOneWidget);
    client.close();
  });

  testWidgets('shows an error message when the search request fails',
      (tester) async {
    final client = MockClient(
      (request) async => http.Response('server error', 503),
    );
    final repository = YouTubeSearchRepository(
      client: client,
      baseUrl: 'https://rzx-music.paingkyawthu512.workers.dev',
    );

    await tester.pumpWidget(buildScreen(repository));
    await tester.enterText(find.byType(TextField), 'Imagine Dragons');
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Search unavailable'), findsOneWidget);
    expect(
      find.text('Could not load search results. Please try again.'),
      findsOneWidget,
    );
    client.close();
  });

  testWidgets('shows an empty state when the API returns no results',
      (tester) async {
    final client = MockClient(
      (request) async => http.Response(jsonEncode({'items': []}), 200),
    );
    final repository = YouTubeSearchRepository(
      client: client,
      baseUrl: 'https://rzx-music.paingkyawthu512.workers.dev',
    );

    await tester.pumpWidget(buildScreen(repository));
    await tester.enterText(find.byType(TextField), 'unknown query');
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(find.text('No results found'), findsOneWidget);
    client.close();
  });
}
