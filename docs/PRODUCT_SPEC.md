# RZX Music — Product Requirements

**Document status:** Draft  
**Product stage:** Early planning  
**Platforms:** iOS and Android  
**Framework:** Flutter + Dart (selected)  
**Visual direction:** Premium Modern Dark with Electric Blue accents  
**Languages:** English and Myanmar (planned)  
**Primary discovery source:** YouTube (selected; subject to YouTube API and player policies)

## 1. Product vision

RZX Music is a premium-style music discovery app for iOS and Android. It helps users discover music through YouTube and play selected videos using YouTube's supported embedded player experience, presented within a polished RZX Music interface.

RZX Music is not intended to extract, download, or re-stream YouTube audio. The YouTube player and its required branding, controls, ads, and playback behavior must remain compliant with the applicable YouTube terms and developer policies.

## 2. Target experience

The app should make it easy for a user to:
- Discover music videos and artists available on YouTube.
- Search YouTube for music-related videos.
- View useful video information such as title, channel, and thumbnail.
- Open and play a selected item using the supported YouTube embedded player.
- Save items to an in-app favorites list or playlist as references, subject to API and platform policy.
- Browse recently viewed or selected items where permitted.
- Adjust basic appearance and language settings.

## 3. MVP scope

### Must have
- Premium Home / discovery screen
- Search screen backed by YouTube Data API
- Search results showing video thumbnail, title, and channel
- YouTube embedded player integration for playback
- Player screen styled consistently with RZX Music while keeping the YouTube player visible and functional
- Loading, no-results, network-error, and unavailable-video states
- Basic in-app saved list / playlist of YouTube video references, subject to applicable terms
- Settings screen
- English interface strings, with Myanmar localization planned

### Should have
- Favorites / saved videos
- Recently viewed items
- Music discovery categories and curated sections
- Myanmar and English interface strings
- Dark theme with Electric Blue accent
- Accessibility labels and scalable text

### Not in the first MVP
- Extracting YouTube audio streams or converting videos to MP3
- Downloading YouTube videos or audio
- Audio-only playback that hides or separates the YouTube player
- Background playback or lock-screen audio controls for YouTube content unless expressly supported by an authorized YouTube product/API
- Removing, obscuring, or altering YouTube ads, branding, or required player controls
- Uploading or distributing copyrighted music
- Paid subscriptions, social features, or recommendation engine

## 4. Design principles

- Give the app a premium music-discovery look without disguising or replacing the required YouTube player.
- Keep the selected video and its playback state clear.
- Use consistent spacing, typography, and iconography.
- Provide clear loading, empty, offline, unavailable-video, and error states.
- Respect device safe areas and accessibility settings.
- Avoid visual clutter and unnecessary animations.

## 5. Platform and technical decisions

Selected:
- Cross-platform framework: Flutter + Dart
- Primary discovery source: YouTube
- Playback approach: supported YouTube embedded player; no audio extraction
- Visual direction: Modern Dark + Electric Blue
- State management: Riverpod is the proposed choice, pending implementation

Still to decide:
- Exact Flutter YouTube player integration package / platform implementation after checking current maintenance and policy compatibility
- YouTube Data API project, quota, API key restrictions, and any required OAuth scopes
- Minimum supported iOS and Android versions
- Whether sign-in is needed for any user-specific YouTube features
- Local persistence approach for saved video references and settings
- Final app identifier / bundle ID

## 6. Privacy and permissions

Request only permissions required by implemented features. Do not request access to the user's local music library for the YouTube-based MVP. Keep API credentials out of source control; restrict keys appropriately and consider a backend proxy if required to protect credentials and enforce quotas. Explain any account connection clearly before asking the user to sign in.

## 7. MVP acceptance criteria

The MVP is ready for internal testing when:
- The app launches on supported iOS and Android test devices.
- Search returns YouTube video results using the approved API.
- Results display accurate title, channel, and thumbnail information.
- Selecting a result opens the supported embedded YouTube player.
- Playback follows the embedded player's required behavior and controls.
- Unavailable, restricted, and network-error states are understandable.
- Saved video references persist locally if included.
- No API secrets or signing credentials are committed to Git.
- The implementation has been reviewed against current YouTube API Services Terms and Developer Policies.

## 8. Release policy

Do not publish download links until signed builds have been produced and tested. Each release should include a version number, release notes, supported platforms, and verified assets. Do not describe the app as supporting background or audio-only playback for YouTube content unless an authorized integration explicitly permits it.
