# Troubleshooting
- No sidebar: the window must be full-screen landscape. Force-close Spotify and reopen it.
- Sidebar looks broken: post the Darwin notification `com.mr1charles.spotifyipad.toggle` (e.g. `/var/mobile/np com.mr1charles.spotifyipad.toggle`) to switch the tweak off and on at runtime.
- Library shortcut does nothing: Spotify may have changed its views; use the Your Library entry instead.
- Log: `tmp/sp_log.txt` in Spotify's data container.
- If Spotify crashes at launch, remove the tweak (see UNINSTALLATION.md).
