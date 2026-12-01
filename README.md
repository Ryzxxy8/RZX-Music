# RZX Music

**A modern music discovery app for iOS and Android.**  
**iOS နှင့် Android အတွက် ခေတ်မီ Music Discovery App။**

> Status: **Early development** — Flutter UI foundation and YouTube Search integration are available on feature branches. The deployed Cloudflare Worker search endpoint has been verified with a live request. Embedded playback, generated native platform projects, device builds, and public releases are not complete yet.

## ✨ Product direction

- Cross-platform app: Flutter + Dart
- Visual direction: Modern Dark with Electric Blue accents
- State management dependency: Riverpod (dependency present; feature usage is evolving)
- Primary discovery source: YouTube Search API through the Cloudflare Worker backend
- Playback: supported YouTube embedded player only
- Languages: English now; Myanmar localization planned

## ✅ Implemented

- Material 3 dark theme and Electric Blue accent
- Home, Search, Library, and Settings navigation
- Discovery and empty-state UI placeholders
- Mini-player placeholder (not functional playback)
- Flutter GitHub Actions workflow for dependency install, analysis, and widget tests
- Initial Home screen widget test
- YouTube search result model and response parsing
- Search HTTP repository and Search screen loading, results, empty, and error states
- Cloudflare Worker backend endpoint for YouTube search
- Live verification of the deployed Worker search endpoint (10 results returned for an `Imagine Dragons` query)
- Flutter repository default endpoint configuration for the Cloudflare Worker on `feature/connect-cloudflare-search-api`

## 🚧 Not implemented yet

- YouTube embedded player and playback controls
- Saved-video persistence and playlists
- Generated iOS and Android platform projects
- Myanmar localization
- Physical-device builds and release artifacts
- End-to-end verification of the Flutter app calling the deployed Worker on a device

## 🧰 Technology

| Area | Current state |
|---|---|
| Framework | Flutter |
| Language | Dart |
| State management | Riverpod dependency present; feature usage evolving |
| HTTP client | `http` package; Cloudflare Worker endpoint configured as the default search API on the integration branch |
| Backend | Cloudflare Worker; YouTube API key remains server-side |
| CI | GitHub Actions Flutter CI |
| Tests | Initial Home widget test and YouTube search repository unit tests |
| API credentials | Must remain server-side; never commit keys |

## 🗂️ Repository structure

```text
RZX-Music/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/
│       └── flutter-ci.yml
├── backend/
│   └── cloudflare-worker/
│       ├── package.json
│       └── src/
│           └── index.js
├── docs/
│   ├── DEVELOPMENT_STATUS.md
│   ├── PRODUCT_SPEC.md
│   ├── PROJECT_STRUCTURE.md
│   ├── ROADMAP.md
│   └── TECHNICAL_ARCHITECTURE.md
├── lib/
│   ├── features/
│   │   └── search/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   └── main.dart
├── test/
│   ├── features/
│   │   └── search/
│   └── widget_test.dart
├── analysis_options.yaml
├── pubspec.yaml
├── CONTRIBUTING.md
├── README.md
└── SECURITY.md
```

## 🚀 Development

The repository has a Flutter application entry point and a GitHub Actions workflow. To run locally, use a Flutter SDK compatible with the SDK constraint in `pubspec.yaml`:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

iOS builds require macOS with Xcode. Android builds require the Android toolchain. GitHub CI success does not by itself confirm a physical-device build.

## 🔐 YouTube and security requirements

- Use YouTube Data API only for permitted search metadata.
- Keep the YouTube API key on a backend; do not ship it in the Flutter app or commit it to Git.
- The Flutter app sends search requests to the Cloudflare Worker endpoint: `https://rzx-music.paingkyawthu512.workers.dev/api/youtube/search`.
- Play selected videos through an authorized YouTube embedded player.
- Do not extract, download, cache, or separately play YouTube audio/video.
- Preserve required player controls, branding, ads, and playback behavior.
- Review current YouTube API Services Terms and Developer Policies before release.

## 🗺️ Roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md) and [docs/DEVELOPMENT_STATUS.md](docs/DEVELOPMENT_STATUS.md) for the implementation status.

## 🤝 Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) before proposing changes. Never include API keys, passwords, signing credentials, or private tokens.

## 📄 License

No license has been selected yet. Do not assume the source may be reused, redistributed, or modified until a license is added.

---

**RZX Music** · A project by **RZX**
