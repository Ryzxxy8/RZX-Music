# RZX Music — Technical Architecture

**Status:** Search API and initial embedded YouTube player implemented  
**Framework:** Flutter + Dart  
**State management:** Riverpod dependency present  
**Primary discovery source:** YouTube  
**Playback:** Supported YouTube embedded player only

## 1. Current implementation

- Flutter app entry point at `lib/main.dart`.
- Material 3 dark theme with Electric Blue accents.
- Home, Search, Library, and Settings screens.
- Initial GitHub Actions workflow for dependency installation, static analysis, and widget tests.
- Riverpod is included in `pubspec.yaml`; feature-specific state architecture is still being developed.

The current Search screen is a UI placeholder, not a working YouTube search client.

## 2. Planned search data flow

1. User enters a query in the Flutter Search screen.
2. Client validates the query.
3. Client calls a controlled backend endpoint, for example `GET /api/youtube/search?query=<encoded-query>`.
4. Backend validates the request and calls YouTube Data API using a server-side API key.
5. Backend returns a minimal normalized response containing video ID, title, channel title, thumbnail URL, and optional publication date.
6. Flutter parses and displays the results.
7. Selecting a result opens it through a supported YouTube embedded player integration.

### Example normalized response

```json
{
  "items": [
    {
      "videoId": "VIDEO_ID",
      "title": "Video title",
      "channelTitle": "Channel name",
      "thumbnailUrl": "https://example.invalid/thumbnail.jpg",
      "publishedAt": "2026-01-01T00:00:00Z"
    }
  ],
  "nextPageToken": null
}
```

The example is a contract illustration, not a live API response.

## 3. Credential and backend boundary

- Never place a YouTube Data API key in Dart source, app assets, build arguments embedded in a distributed binary, or Git history.
- Flutter should call the backend endpoint; the backend stores and uses the key.
- Apply API restrictions, quota monitoring, request validation, rate limiting, and safe error handling on the backend.
- Do not claim live search is operational until the backend is deployed and tested against the real API.

## 4. Suggested Flutter feature layout

```text
lib/
  core/
    config/
    networking/
  features/
    search/
      data/
      domain/
      presentation/
    home/
    library/
    player/
    settings/
  main.dart
test/
  features/
    search/
```

Introduce only the folders and abstractions needed by each implemented feature.

## 5. Player integration

Playback uses `youtube_player_flutter` 11, which is powered by the official YouTube IFrame Player API. It requires Dart 3.14+, Flutter 3.50+, Android API 24+, and iOS 15+. iOS builds require Swift Package Manager; CocoaPods is not supported. Keep the YouTube player visible and functional, preserving required controls, branding, ads, and playback behavior.

## 6. Policy and product constraints

- Use YouTube Data API only for documented and permitted capabilities.
- Do not extract, download, cache, or separately play YouTube audio/video.
- Do not hide or remove required player controls, branding, or ads.
- Do not promise background or audio-only playback for YouTube content unless explicitly authorized by an applicable YouTube product/API.
- Review current YouTube API Services Terms and Developer Policies before implementation and release.

## 7. Build and release

GitHub Actions currently runs Flutter dependency installation, analysis, and widget tests. This is not equivalent to a physical-device build. iOS builds require macOS with Xcode; Android builds require the Android toolchain. Keep signing credentials and API secrets out of the repository.
