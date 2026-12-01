# Project Structure

This document describes the intended organization of RZX Music. It is a planning guide, not a claim that application code already exists.

## Current repository

```text
RZX-Music/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   └── PULL_REQUEST_TEMPLATE.md
├── docs/
├── .gitignore
├── CONTRIBUTING.md
├── README.md
└── SECURITY.md
```

## Proposed application layout

The exact framework has not been selected. Keep platform-specific code separated and share business logic only where it makes the app easier to maintain.

A possible future layout:

```text
RZX-Music/
├── apps/
│   ├── ios/
│   └── android/
├── shared/
│   ├── domain/
│   └── design/
├── docs/
├── .github/
└── README.md
```

This is a proposal only. Confirm the technology stack before creating these application directories.

## Planned feature areas

- Library: browse and organize available audio
- Player: play, pause, seek, and manage playback queue
- Playlists: create and edit user playlists
- Search: find tracks and artists
- Settings: playback and appearance preferences

## Design direction

- Modern Dark interface
- Electric Blue accent color
- Clear typography and accessible controls
- Responsive layouts for different mobile screen sizes

## Engineering principles

- Keep secrets out of source control.
- Prefer small, testable components.
- Handle audio interruptions and lifecycle changes carefully.
- Document platform-specific setup.
- Add tests alongside new behavior.
