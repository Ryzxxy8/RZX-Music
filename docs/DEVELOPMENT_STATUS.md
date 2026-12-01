# RZX Music — Development Status

**Status date:** 2026-12-02  
**Default branch:** `main`  
**Current work branch:** `feature/connect-cloudflare-search-api` (based on `feature/youtube-search`)  
**Current milestone:** Flutter client connected to deployed YouTube Search API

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

`feature/youtube-search` contains the search UI, result model, HTTP repository, Cloudflare Worker source, and related tests. `feature/connect-cloudflare-search-api` is based on that branch and configures the Flutter repository to use `https://rzx-music.paingkyawthu512.workers.dev` by default. A test verifies the default API origin, path, and query parameter. Keep this work on the feature branch until CI and review are complete. Do not merge to `main` without user approval.

## Validation

The deployed Cloudflare Worker returned 10 YouTube search results for `Imagine Dragons` in a user-provided live test response. This verifies the backend search endpoint. The new Flutter client default-URL change is awaiting GitHub Actions validation. CI success will confirm dependency installation, static analysis, and tests, but not iOS/Android device builds or a release.

## Important security boundary

The Flutter client contains only the public Cloudflare Worker URL; the YouTube Data API key remains server-side as a Cloudflare secret. Search requests use `/api/youtube/search?query=...`. The backend was verified with a live response. Do not put API keys in Flutter code, Git history, or app build arguments.
