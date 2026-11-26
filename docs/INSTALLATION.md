# Installation
1. Build: `make package` (needs Theos with the iOS 16.5 SDK). The deb lands in `packages/`.
2. Copy it to the iPad and install: `dpkg -i com.mr1charles.spotifyipad_0.1.0-1+debug_iphoneos-arm64.deb` (as root), or open it in Sileo.
3. Force-close and reopen Spotify. In full-screen landscape the sidebar appears.
The tweak only loads inside `com.spotify.client`.
