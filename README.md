# SpotifyiPad

A rootless Theos tweak that gives the installed Spotify app a persistent iPad-style left sidebar in full-screen landscape. It does not replace Spotify and does not touch accounts, playback or downloads.

## How it works
Spotify already has a two-pane iPad layout (content plus a Now Playing pane on the right) that reflows from its window size. The tweak shrinks Spotify's main window by 200 pt from the left and shows a separate sidebar window in the freed space. Spotify then lays itself out as if it were in a narrower Split View window. The sidebar buttons call Spotify's own tab and library handlers, so navigation is the real app navigation. Class names were taken from runtime inspection of Spotify 9.2.2 (see docs/evidence).

## Sidebar
Home, Search, Your Library, Premium, Create, and Library shortcuts: Liked Songs, Playlists, Albums, Artists. Podcasts is not offered because this Spotify build has no Podcasts filter in the library.

## Supported
- iPad 8th gen (iPad11,7), iPadOS 18.6, Dopamine (rootless), Spotify 9.2.2 (build 920202587). Other versions are untested; the tweak falls back to stock Spotify if its classes are missing.

## Install
See docs/INSTALLATION.md. Uninstall: docs/UNINSTALLATION.md. Problems: docs/TROUBLESHOOTING.md. Status of every requirement: REQUIREMENTS.md.

## Version history
- 0.1.0: sidebar only in full-screen landscape (width >= 1000 pt); Podcasts entry removed; Library shortcuts verified.
- 0.0.1: first working prototype.

## Dependencies
mobilesubstrate (ElleKit under Dopamine).

## Known limitations
- Sidebar appears only when Spotify's window is at least 1000 pt wide (full landscape). Portrait, Split View and Slide Over keep Spotify's native layout.
- Sidebar highlight follows sidebar taps, not changes made inside Spotify.
- Library shortcuts work through Spotify's private view classes and may break with other Spotify versions.
- Debug helpers (hierarchy dump via Darwin notification, log file in the app tmp dir) are still compiled in.
