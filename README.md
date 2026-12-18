# TiviStream for Amazon Fire TV

A native **Amazon Fire TV / Fire OS** IPTV player built with **Kotlin, Jetpack Compose, Media3/ExoPlayer, and Room SQLite** (zero Google Play Services), modeled after **TiviMate Premium** and tuned for **Strong 8K IPTV**.

## Key Features
- **Multi-Playlist Support**: Add multiple **Strong 8K (Xtream Codes)** accounts and **M3U / M3U8 + XMLTV EPG** playlists simultaneously. Enable/disable or reorder playlists anytime.
- **Phone / PC Web Paste Setup**: Typing long Strong 8K URLs with a Fire TV remote is painful—open `Add Strong 8K Playlist` and visit `http://<YOUR_FIRE_TV_IP>:8787` from your phone or laptop browser to paste your Server URL, Username, and Password straight into the TV!
- **TiviMate-Style TV Guide + Live Preview**: Split-screen Live TV preview, program details, Groups column, and scrollable horizontal EPG timeline with catch-up playback support.
- **Favorite Channels**: Star/unstar channels anywhere, browse the `Favorites` tab or `★ Favorites` group, and reorder your favorites list with the Fire TV D-Pad.
- **Remove / Hide & Reorder Channels & Groups**:
  - **D-Pad Inline Reorder Mode**: Long-press OK or press **Menu (☰)** on any channel or group → **Reorder**, then move it up/down with the D-Pad (`◀`/`▶` jumps 10 rows).
  - **Remove / Hide**: Hide individual channels or whole groups without losing your customizations. Refreshing Strong 8K preserves all favorites, hidden items, and custom ordering!
  - **Channel Manager**: Bulk filter Strong 8K's 200+ groups (e.g., search `US` and click **Keep Only Matching**), restore hidden channels/groups, or build **Custom Groups** across playlists.
- **Multi-View (Up to 4 Streams)**: Watch 1, 2, 3, or 4 channels side-by-side with D-Pad audio-focus switching.
- **Movies (VOD) & Series**: Full Strong 8K VOD & Series catalogs, seasons/episodes, resume watching, and track selection.
- **Backup & Restore**: Export and restore your playlists, favorites, custom groups, hidden items, and channel order as JSON.

---

## Building `TiviStream-FireTV.apk`

### Option A — Build on Windows (1-Click Script)
Open PowerShell in this folder and run:
```powershell
.\install-and-build-apk.ps1
```
This installs Temurin JDK 17, Android SDK (API 34), and Gradle 8.9 in your user folder (no admin prompt), runs unit tests, and outputs `TiviStream-FireTV.apk`.

### Option B — Build in the Cloud (GitHub Actions)
Push this folder to a GitHub repository and run the **Build TiviStream Fire TV APK** workflow under the **Actions** tab to download `TiviStream-FireTV.apk` with zero local installs.

---

## Installing onto Your Fire TV

### Method 1 — Using the Fire TV "Downloader" App (Easiest, No ADB Needed)
1. On your Fire TV: **Settings → My Fire TV → Developer Options → Install unknown apps → Downloader → ON**.
   *(If Developer Options is hidden, go to **Settings → My Fire TV → About**, highlight your device name, and press **OK 7 times**.)*
2. On your Windows PC, double-click **`Start-Downloader-Server.bat`** (or run `.\build-and-serve-downloader.ps1` in PowerShell). It builds `TiviStream-FireTV.apk` (if not built yet) and prints a short URL like:
   `http://192.168.1.XXX:8088/app.apk`
3. Open **Downloader** on your Fire TV, enter that exact URL, and click **Go** → **Install**.

### Method 2 — Over Wi-Fi via ADB
1. On your Fire TV: **Settings → My Fire TV → Developer Options → ADB Debugging → ON** (and allow Install Unknown Apps if prompted).
   *(Tip: If Developer Options is hidden, go to **Settings → My Fire TV → About**, select your device name, and press **OK 7 times**.)*
2. Find your Fire TV IP under **Settings → My Fire TV → About → Network**.
3. Run:
```powershell
.\sideload-firetv.ps1 -FireTvIp 192.168.1.XXX
```

---

## Fire TV Remote Controls
| Button | Action |
| --- | --- |
| **D-Pad ▲ ▼ ◀ ▶** | Navigate guide / channels / groups |
| **OK (Center)** | Tune channel / Second OK goes Fullscreen |
| **Long-Press OK** or **☰ Menu** | Open Channel or Group Context Menu (Favorite, Reorder, Remove/Hide, Multi-View) |
| **◀ (Left)** in Fullscreen | Open translucent Quick Channel Drawer |
| **▼ (Down)** in Fullscreen | Open Recent Channels Bar |
| **▲ / ▼** in Fullscreen (OSD closed) | Channel Up / Channel Down surfing |
| **BACK** | Close menu / Exit Fullscreen / Save Reorder Mode |
