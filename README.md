# RZX Music

**A modern music discovery app for iOS and Android.**  
**iOS နှင့် Android အတွက် ခေတ်မီ Music Discovery App။**

> Status: **Early development** — Flutter UI foundation, YouTube Search API backend, and client search integration are present on feature branches. Embedded playback, native platform builds, and public releases are not complete yet.

## ✨ Product direction

- Cross-platform app: Flutter + Dart
- Visual direction: Modern Dark with Electric Blue accents
- State management dependency: Riverpod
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

## 🚧 Not implemented yet

- YouTube Data API search through the Cloudflare Worker backend (verified with a live search request)
- YouTube search result model, loading/error/result UI, and HTTP repository
- YouTube embedded player
- Saved-video persistence and playlists
- Generated iOS and Android platform projects
- Myanmar localization
- Device builds and release artifacts

## 🧰 Technology

| Area | Current state |
|---|---|
| Framework | Flutter |
| Language | Dart |
| State management | Riverpod dependency present; feature usage evolving |
| HTTP client | `http` package; Cloudflare Worker endpoint configured as the default search API |
| CI | GitHub Actions Flutter CI |
| Tests | Initial widget test; expand with each feature |
| API credentials | Must remain server-side; never commit keys |

## 🗂️ Repository structure

```text
RZX-Music/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/flutter-ci.yml
├── docs/
│   ├── DEVELOPMENT_STATUS.md
│   ├── PRODUCT_SPEC.md
│   ├── PROJECT_STRUCTURE.md
│   ├── ROADMAP.md
│   └── TECHNICAL_ARCHITECTURE.md
├── lib/
│   └── main.dart
├── test/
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
