# RZX Music — Technical Architecture

**Status:** Proposed architecture  
**Framework:** Flutter + Dart  
**Primary content source:** YouTube  
**Playback:** YouTube embedded player

## 1. High-level structure

- **Flutter presentation layer:** Home, Search, Library, Video Player, and Settings screens.
- **Application state:** Riverpod (proposed) for search, saved references, navigation-related state, and player UI state.
- **YouTube data layer:** a repository/service that calls YouTube Data API endpoints needed for search and video metadata.
- **Player integration:** evaluate `youtube_player_flutter` 11.x, which currently uses the official YouTube IFrame Player API through the `youtube_player` engine. Confirm package compatibility and policy compliance in a real device build before locking the dependency. The app must preserve required player functionality, branding, controls, and ads.
- **Local persistence:** store user preferences and saved YouTube video IDs / references locally; do not store downloaded YouTube media.
- **Backend:** not required for the first prototype unless needed to protect API credentials, manage quotas, or support a future authorized account feature.

## 2. Main data flow

1. User enters a search query.
2. Search controller validates the query and calls the YouTube data repository.
3. Repository requests permitted video search metadata.
4. UI renders results using returned title, channel, thumbnail, and video ID.
5. User selects a result.
6. Player screen loads that video through the supported embedded YouTube player.
7. User may save the video reference to a local list, subject to current platform terms.

## 3. Suggested Flutter folder layout

```
lib/
  app/
    app.dart
    router.dart
    theme/
      app_theme.dart
  core/
    config/
    errors/
    networking/
    storage/
    widgets/
  features/
    home/
      data/
      domain/
      presentation/
    search/
      data/
      domain/
      presentation/
    library/
      data/
      domain/
      presentation/
    player/
      domain/
      presentation/
    settings/
      data/
      domain/
      presentation/
  l10n/
  main.dart
```

## 4. Candidate player package

Current package research (December 1, 2026): `youtube_player_flutter` 11.0.0 is listed on pub.dev and uses the official YouTube IFrame Player API. Its published requirements are Dart 3.14+ / Flutter 3.50+, Android API 24+, and iOS 15+; iOS uses Swift Package Manager. These requirements are a candidate baseline only and must be checked against the Flutter toolchain available for the project before implementation. The older `youtube_player_iframe` package is marked no longer maintained / superseded, so it should not be selected for a new project without a strong reason.

Package reference: https://pub.dev/packages/youtube_player_flutter

## 5. Important constraints

- Use YouTube Data API only for capabilities documented and permitted by the API.
- Use an authorized embedded player for playback.
- Do not extract, download, cache, or separately play YouTube audio/video.
- Do not obscure or remove required player controls, branding, or ads.
- Do not promise background or audio-only playback for YouTube content unless an explicitly authorized YouTube capability permits it.
- Protect API keys. Do not commit secrets to Git. Apply API restrictions and review whether a backend proxy is needed.
- Review the current YouTube API Services Terms and Developer Policies before implementation and release.

## 6. Initial implementation milestones

1. Create Flutter project scaffold and verify it builds.
2. Add app theme, navigation, and placeholder screens.
3. Add YouTube Data API search service and result models.
4. Build the Search screen with loading, empty, and error states.
5. Integrate and test the embedded YouTube player.
6. Add local saved-video references and playlists.
7. Add Myanmar / English localization.
8. Test on Android and iOS, then review policy compliance.

## 7. Build and release notes

Flutter supports a shared codebase, but iOS signing and release builds require macOS with Xcode or a compatible macOS cloud build service. Android builds can be produced in a suitable Linux or cloud environment. Keep signing credentials and API secrets out of the repository.
