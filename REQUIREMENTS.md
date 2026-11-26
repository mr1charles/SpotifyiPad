# Requirements status (device: iPad11,7, iPadOS 18.6, Dopamine; Spotify 9.2.2 build 920202587; tested 2026-11-26)
Original Spotify before modification: 9.2.2 (920202587), stock layout with bottom tab bar (screenshot-verified after uninstall).

| # | Category | Status | Evidence / note |
|---|----------|--------|-----------------|
| 1 | Spotify injection | VERIFIED | Tweak loads in com.spotify.client, no crash logs after the last fix |
| 2 | iPad interface | VERIFIED | Sidebar + two-pane layout in full landscape (screenshots) |
| 3 | Navigation / sidebar | VERIFIED | Home, Search, Your Library, Premium, Create, Liked Songs, Playlists, Albums, Artists all tested. Podcasts: BLOCKED, no such filter in this Spotify build |
| 4 | Home | VERIFIED | Home shows reflowed grids and shelves |
| 5 | Search | IMPLEMENTED | Tab opens; search queries not exercised |
| 6 | Library | VERIFIED | Filters Playlists/Albums/Artists and Liked Songs open correctly, also while another filter is active |
| 7 | Playlists / albums | TESTING | Library lists verified; opening an individual playlist/album page not tested |
| 8 | Now Playing | VERIFIED | Persistent right pane with artwork, title, artist, progress, controls |
| 9 | Playback controls | TESTING | Play/pause verified from mini player and pane; progress advances. Next, previous, shuffle, repeat, volume not exercised (free account was playing an ad) |
| 10 | Portrait | NOT STARTED | Cannot rotate the iPad over SSH; sidebar is disabled below 1000 pt so portrait uses native Spotify layout, unverified |
| 11 | Landscape | VERIFIED | Both landscape orientations not compared; one landscape orientation verified |
| 12 | Multitasking | BLOCKED | Cannot drive Split View / Stage Manager over SSH. Sidebar hides below 1000 pt by design, unverified |
| 13 | Spotify Connect | TESTING | Connect button remains visible and untouched; no device switch tested |
| 14 | Auth / account | VERIFIED | Account stays signed in across install, uninstall, reinstall |
| 15 | Stability / performance | TESTING | No new Spotify crashes in this session; no long soak test |
| 16 | Installation | VERIFIED | dpkg -i from the built deb |
| 17 | Uninstallation | VERIFIED | dpkg -r restores stock layout |
| 18 | Repository / release | IMPLEMENTED | Local git repo, docs, LICENSE; GitHub publishing not done |
| 19 | Physical-device testing | IN PROGRESS | All evidence above is from the physical iPad |

Downloads and background audio were not touched by the tweak and were not specifically tested.
