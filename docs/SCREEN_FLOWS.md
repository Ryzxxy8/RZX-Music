# RZX Music — Screen Flows

**Status:** UX planning draft. These flows describe intended behavior; they are not implemented screens.

## 1. Main navigation

Proposed bottom navigation:
1. **Home** — music discovery and featured YouTube music videos
2. **Search** — search YouTube for music videos and artists
3. **Library** — saved video references and in-app playlists
4. **Settings** — appearance, language, and app information

A compact now-playing strip may appear when a YouTube item is selected, but it must not imply unsupported background or audio-only playback. Tapping it opens the player screen.

## 2. Home

Purpose: help users discover music videos.

Suggested content:
- RZX Music header
- Featured / curated music-video sections
- Popular or trending discovery section when supported by available API data
- Recently viewed items (if stored)
- Search action
- Mini-player / selected-video strip when relevant

States:
- First use: explain that music playback uses the YouTube player.
- Loading: show lightweight placeholders.
- Empty: suggest searching for an artist or song.
- Error: explain the issue and provide retry where appropriate.

## 3. Search

Purpose: find music videos on YouTube.

Flow:
1. User opens Search.
2. User enters a song title, artist, or other query.
3. The app requests matching video results from YouTube Data API.
4. Results display thumbnail, title, and channel.
5. User selects a result to open its player screen.

States: empty query, no results, loading, quota / API error, network error, and unavailable result.

## 4. Library

Purpose: organize saved YouTube video references.

Suggested sections:
- Saved videos
- In-app playlists
- Recently viewed (if enabled)

Playlist flow:
1. Select Create playlist.
2. Enter a playlist name.
3. Save the playlist.
4. Add YouTube video references from a result or player screen.
5. Reorder or remove saved references.

Saved items are references to YouTube content, not downloaded audio or video files. Any persistence or presentation must follow applicable YouTube terms.

## 5. Video Player

Purpose: play the selected YouTube item through the supported embedded player.

Screen content:
- Visible and functional YouTube embedded player
- Video title and channel information
- YouTube-required controls, branding, and ads as applicable
- Save / add-to-playlist action where permitted
- Related app navigation that does not obstruct required player functionality

The app must not extract the audio stream, hide the video to create an audio-only player, suppress ads, or claim unsupported background playback. The embedded player owns playback controls and behavior.

States:
- Loading player
- Playing / paused (reflect the embedded player's actual state)
- Video unavailable or restricted
- Network / player error
- User exits player

## 6. Settings

Proposed groups:
- Appearance: dark theme and accent
- Language: English / Myanmar
- About: app version, licenses, and acknowledgements
- Privacy: explain data and API usage

Do not show settings for features that have not been implemented. Do not add a background-playback toggle for YouTube content unless a supported authorized capability is available.

## 7. Visual direction

- Background: near-black / charcoal
- Surfaces: layered dark gray
- Accent: Electric Blue
- Text: high-contrast primary and muted secondary text
- Cards: artwork / thumbnail-led discovery cards
- Controls: touch-friendly app navigation and save actions
- Motion: subtle transitions that do not interfere with the embedded player

## 8. Open UX decisions

- Final navigation labels and icons
- Exact Home discovery sections and data source
- Whether user sign-in is needed
- Local storage method for saved video references
- Supported player package / implementation
- Minimum text sizes and accessibility review
