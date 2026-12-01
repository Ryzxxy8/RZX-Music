# RZX Music — Product Requirements

**Document status:** Draft  
**Product stage:** Early planning  
**Platforms:** iOS and Android  
**Visual direction:** Modern Dark with Electric Blue accents  
**Languages:** English and Myanmar (planned)

## 1. Product vision

RZX Music is planned as a modern mobile music player focused on a clean interface and straightforward music listening. The first milestone is a reliable minimum viable player, not a large streaming platform.

## 2. Target experience

The app should make it easy for a user to:
- Find music available from supported sources.
- Start, pause, resume, and seek playback.
- See the currently playing track.
- Move between tracks and manage a playback queue.
- Create and revisit playlists.
- Search the available music library.
- Adjust basic playback and appearance settings.

The initial supported music sources and formats still need to be confirmed before implementation.

## 3. MVP scope

### Must have
- Home / music library screen
- Track list with title, artist, and artwork when available
- Mini-player and full now-playing screen
- Play, pause, previous, next, and seek controls
- Playback queue
- Basic playlist creation and editing
- Search across available library items
- Settings screen
- Clear permission and error states

### Should have
- Favorites / liked tracks
- Recently played list
- Myanmar and English interface strings
- Dark theme with Electric Blue accent
- Accessibility labels and scalable text

### Not in the first MVP
- User accounts and cloud sync
- Social feed or public profiles
- Paid subscriptions or payment processing
- Recommendation engine
- Uploading or distributing copyrighted music
- Online streaming catalog, unless a lawful provider and its API terms are selected

## 4. Design principles

- Prioritize the currently playing music.
- Keep primary playback controls easy to reach.
- Use consistent spacing, typography, and iconography.
- Provide clear loading, empty, offline, and error states.
- Respect device safe areas and accessibility settings.
- Avoid visual clutter and unnecessary animations.

## 5. Platform and technical decisions still open

These decisions must be made before generating the runnable application:
- App framework: Flutter, React Native, or native Swift + Kotlin
- Audio playback library / platform APIs
- Supported local audio formats and library access approach
- Background playback and lock-screen control requirements
- Metadata and artwork handling
- Minimum supported iOS and Android versions
- Whether any backend is needed for the MVP

## 6. Privacy and permissions

Request only permissions needed for selected features. Explain why access is required before prompting. Do not upload a user's music library or listening history to a server unless a clearly described feature requires it and the user agrees.

## 7. MVP acceptance criteria

The MVP is ready for internal testing when:
- The app launches on supported iOS and Android test devices.
- A user can browse available tracks.
- Playback controls operate reliably.
- Track changes update the player UI.
- The queue can be viewed and managed.
- A playlist can be created and tracks can be added.
- Search returns matching library items.
- Empty, permission-denied, and playback-error states are understandable.
- No secrets or signing credentials are committed to Git.

## 8. Release policy

Do not publish download links until signed builds have been produced and tested. Each release should include a version number, release notes, supported platforms, and verified assets.
