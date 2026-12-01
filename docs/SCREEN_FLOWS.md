# RZX Music — Screen Flows

**Status:** UX planning draft. These flows describe intended behavior; they are not implemented screens.

## 1. Main navigation

Proposed bottom navigation:
1. **Home** — library overview and recently played items
2. **Search** — search available tracks and artists
3. **Library** — tracks, playlists, and favorites
4. **Settings** — playback, appearance, language, and app information

A persistent mini-player sits above the bottom navigation while a track is selected or playing.

## 2. Home

Purpose: provide a quick route back to music.

Suggested content:
- Greeting / RZX Music header
- Recently played
- Playlists
- Browse library action
- Mini-player

States:
- First use: explain how to add or grant access to music, depending on the chosen source.
- Empty library: show a clear next action.
- Loading: show lightweight placeholders.
- Error: explain the issue and provide retry where appropriate.

## 3. Search

Purpose: find music in the available library.

Flow:
1. User opens Search.
2. User enters a title, artist, or album.
3. Matching results appear.
4. User selects a track to play or opens its options.

States: empty query, no results, loading, and search error.

## 4. Library

Purpose: organize music.

Suggested sections:
- All tracks
- Playlists
- Favorites
- Recently played

Playlist flow:
1. Select Create playlist.
2. Enter a playlist name.
3. Save the playlist.
4. Add tracks from a track's options or the playlist screen.
5. Reorder or remove tracks.

## 5. Mini-player and Now Playing

Mini-player:
- Artwork thumbnail
- Track title and artist
- Play / pause
- Tap to open Now Playing

Now Playing:
- Large artwork area
- Track title and artist
- Previous, play / pause, next
- Seek bar and elapsed / remaining time
- Queue access
- Favorite action (planned)

The player must communicate loading, paused, playing, and playback-error states.

## 6. Queue

Flow:
1. Open Queue from Now Playing.
2. View upcoming tracks.
3. Select a track to play next.
4. Remove or reorder tracks.
5. Clear the queue only after a clear user action.

## 7. Settings

Proposed groups:
- Playback: behavior and controls
- Appearance: theme
- Language: English / Myanmar
- Permissions: explain device access
- About: app version, licenses, and acknowledgements

Do not show settings for features that have not been implemented.

## 8. Visual direction

- Background: near-black / charcoal
- Surfaces: layered dark gray
- Accent: Electric Blue
- Text: high-contrast primary and muted secondary text
- Controls: large, touch-friendly playback targets
- Motion: subtle transitions that do not interfere with playback

## 9. Open UX decisions

- Final navigation labels and icons
- Whether Library and Home should be separate tabs
- Exact artwork behavior when metadata is missing
- Supported source and permission onboarding
- Minimum text sizes and accessibility review
