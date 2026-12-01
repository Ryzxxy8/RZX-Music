# RZX Music Roadmap

This roadmap distinguishes implemented work from planned work. A task is complete only after implementation and appropriate verification.

## Phase 0 — Repository foundation

- [x] Create the GitHub repository
- [x] Add project overview, contribution, and security guidance
- [x] Add project structure and roadmap documents
- [x] Add Flutter package manifest and lint configuration
- [x] Add GitHub Actions Flutter CI
- [x] Add initial Home screen widget test

## Phase 1 — Flutter UI foundation

- [x] Add Material 3 dark theme with Electric Blue accent
- [x] Add Home, Search, Library, and Settings navigation
- [x] Add initial discovery, empty-state, and mini-player placeholders
- [ ] Generate and verify iOS and Android platform projects
- [ ] Verify on physical/simulator devices

## Phase 2 — YouTube Search

- [x] Define and implement backend search endpoint with server-side API key
- [x] Add search result model and response parsing
- [x] Add client API repository
- [x] Add search input, submit, and basic validation
- [x] Add loading, results, empty, and error states
- [x] Add repository unit tests
- [x] Verify deployed Cloudflare Worker with a live YouTube Data API search response

## Phase 3 — Embedded playback and library

- [ ] Select and verify a maintained, policy-compliant YouTube embedded player integration
- [ ] Open selected results in the official supported embedded player
- [ ] Preserve required player controls, branding, and ads
- [ ] Add saved video references and local persistence
- [ ] Add basic playlist management

## Phase 4 — Quality and localization

- [ ] Add Myanmar and English localization
- [ ] Expand unit and UI tests
- [ ] Test loading, network loss, unavailable videos, and lifecycle behavior
- [ ] Review accessibility and responsive layouts
- [ ] Test Android and iOS builds

## Phase 5 — Release preparation

- [ ] Configure secure app signing
- [ ] Prepare store listings and privacy disclosures
- [ ] Set up versioning and release notes
- [ ] Publish an internal test release
- [ ] Add verified release assets and download links

## Current position

The repository has completed the repository foundation and has an initial Flutter UI. The current work is the YouTube Search foundation. There is no installable public app release yet.
