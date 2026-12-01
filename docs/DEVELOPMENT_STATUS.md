# RZX Music — Development Status

**Status date:** 2026-12-01  
**Default branch:** `main`  
**Current work branch:** `feature/youtube-search`  
**Current milestone:** YouTube Search foundation

## Implemented on main

- Flutter package manifest and Dart lint configuration.
- Material 3 dark theme with Electric Blue accents.
- Home, Search, Library, and Settings navigation screens.
- Placeholder discovery, empty-library, and mini-player UI.
- Riverpod dependency.
- GitHub Actions workflow runs `flutter pub get`, `flutter analyze`, and `flutter test` on pushes to `main` and `feature/**`, and on pull requests targeting `main`.
- Initial Home screen widget test.
- PR #2 merged into `main`; latest observed main CI run succeeded.

## Not yet implemented on main

- YouTube Data API search.
- Server-side API-key protection / backend proxy.
- Search result models and functional search states.
- YouTube embedded player.
- Saved-video persistence and playlists.
- Generated `ios/` and `android/` platform projects.
- Myanmar localization.
- Physical-device builds and public releases.

## Current feature branch scope

`feature/youtube-search` is created from `main` for the YouTube Search implementation. Work must remain on this branch until reviewed. Do not commit feature work directly to `main`, and do not merge or open a pull request until the user approves after review.

## Validation

The GitHub Actions workflow has succeeded on the merged CI change. This confirms the workflow ran its configured dependency, analysis, and widget-test steps for that commit. It does not confirm iOS/Android device builds or a release.

## Important security boundary

The Flutter client must not contain a YouTube Data API key. Search requests should go to a controlled backend endpoint that holds the key server-side. Until that backend is configured and tested, the client search integration is not a fully operational live YouTube search.
