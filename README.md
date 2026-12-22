<p align="center">
  <img src="./docs/minidesk-banner.svg" alt="MiniDesk — USB Touch Control Deck for Windows" width="100%" />
</p>

<p align="center">
  <strong>English</strong> &nbsp;·&nbsp; <a href="./README.es.md">Español</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows_10%2F11_x64-D5E6F3?style=flat-square&labelColor=23272D" alt="Windows 10/11 x64" />
  <img src="https://img.shields.io/badge/Client-Android_7.0%2B-D4E6DC?style=flat-square&labelColor=23272D&logo=android&logoColor=FAF8F5" alt="Android 7.0+" />
  <img src="https://img.shields.io/badge/Runtime-.NET_10.0_%2B_Kotlin-DCDCF4?style=flat-square&labelColor=23272D&logo=dotnet&logoColor=FAF8F5" alt=".NET 10 + Kotlin" />
  <img src="https://img.shields.io/badge/Connection-USB_Only_(ADB)-F5DDD1?style=flat-square&labelColor=23272D" alt="USB Only (ADB)" />
  <img src="https://img.shields.io/badge/License-MIT-F4E9CA?style=flat-square&labelColor=23272D" alt="MIT License" />
</p>

<p align="center">
  <strong>MiniDesk</strong> turns any Android phone or tablet into a <strong>low-latency USB desktop touch panel</strong> connected exclusively over cable to your Windows PC — fast on older hardware, visually refined, and 100% private.
</p>

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Key Features

| Module | What it provides |
| :--- | :--- |
| **Glass & Aurora UI** | Translucent touch tiles with dynamic blurred album-art backgrounds, smooth infinite carousel, and auto-hiding tab bar. |
| **Media & Spotify Control** | Artwork, interactive scrub bar, instant Windows audio output switching, Spotify favorites, distraction-free queue, and cycle mode (*Normal / Shuffle / Repeat*). |
| **Unified Notification Center** | Displays both Android phone notifications and native Windows notifications (`wpndatabase.db`) in real time, with per-app perimeter lighting and calibrated haptics. |
| **Macro Stream Deck** | Customizable tile grid to launch apps, execute commands, mute audio, turn off the monitor, or lock the PC in one tap. |
| **Live PC Telemetry** | Real-time charts and gauges for CPU, GPU, RAM, network activity, and active processes. |
| **Strict USB Privacy** | No exposed Wi-Fi/LAN server, no telemetry, no background update checks, and no cloud services. All traffic flows through a local `adb reverse` tunnel. |
| **Essential Settings Panel** | Clean local web UI at `http://127.0.0.1:8765/` with optional advanced controls on demand. |

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Architecture

```mermaid
flowchart LR
    subgraph PC["Windows 10 / 11 PC (localhost)"]
        A["MiniDeskAgent.exe (.NET 10)<br/>System tray + local API :8765"]
        W["Windows Media / Core Audio /<br/>PC Counters / wpndatabase.db"]
        W --> A
    end

    subgraph USB["Exclusive USB Tunnel"]
        T["adb reverse tcp:8765 -> tcp:8765"]
    end

    subgraph Android["Android 7.0+ Phone / Tablet"]
        K["MiniDesk.apk (Kotlin + WebView)<br/>com.minidesk.panel"]
        N["NotificationListenerService +<br/>ERM Haptic Engine"]
        N <--> K
    end

    A <--> T
    T <--> K
```

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Compatibility

MiniDesk is built to repurpose almost any Android phone or tablet (Samsung, Xiaomi, Motorola, Pixel, OnePlus, etc.):

- **PC:** 64-bit Windows 10 (`19041+`) or Windows 11 (`win-x64`).
- **Android:** Android **7.0 (API 24)** or higher with **USB Debugging** enabled and up-to-date Android System WebView.
- **Cable:** Data-capable USB cable.

> **Performance note:** Glass layer rendering, tab transitions, and blurred artwork effects were specifically tuned to run smoothly at low CPU usage even on mid-range or older devices (tested on hardware such as Samsung Galaxy A6 running Android 9).

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Quick Installation

### Option A: Prebuilt Releases

1. Download **`MiniDeskAgent-win-x64.zip`** and **`MiniDesk.apk`** from [Releases](https://github.com/Eduardomqz21/MiniDesk/releases).
2. Extract `MiniDeskAgent.exe` into a folder on your PC and run it (the MiniDesk icon appears in the system tray).
3. Install `MiniDesk.apk` on your Android device and enable **USB Debugging** in *Developer options*.
4. Connect the phone over USB, accept the *"Allow USB debugging"* prompt, and launch **MiniDesk**.
5. Open `http://127.0.0.1:8765/` in your browser to customize shortcuts, tabs, and audio outputs.

### Option B: Build from Source

#### Build Prerequisites
- [.NET 10 SDK](https://dotnet.microsoft.com/download)
- [JDK 17](https://adoptium.net/) (`JAVA_HOME`)
- Android SDK Platform **35** & Build Tools **35.0.0** (`ANDROID_HOME`)
- [Android Platform Tools (`adb`)](https://developer.android.com/tools/releases/platform-tools)

#### Build PC + Android with One Script

```powershell
git clone https://github.com/Eduardomqz21/MiniDesk.git
cd MiniDesk
powershell -ExecutionPolicy Bypass -File .\build-minidesk.ps1
```

This generates:
- `dist/win-x64/MiniDeskAgent.exe` (self-contained Windows x64 executable)
- `dist/MiniDesk.apk` (installable `com.minidesk.panel` package)

To compile without auto-copying to `%LOCALAPPDATA%\MiniDesk\app`:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-minidesk.ps1 -SkipInstall
```

To install the APK over USB and grant phone notification listener access:

```powershell
adb install -r .\dist\MiniDesk.apk
adb shell cmd notification allow_listener com.minidesk.panel/net.oxog.phonebox.deskpanel.PhoneNotificationListener
```

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Optional Spotify Integration

Basic media controls (play/pause, next, previous, artwork, and progress bar) work immediately with any Windows media player without accounts or API keys.

If you also want **Favorites**, **Playback Queue**, and **Shuffle/Repeat** synced with Spotify:

1. Open [Spotify for Developers Dashboard](https://developer.spotify.com/dashboard) and create a new app.
2. Under **Redirect URIs**, add:
   ```text
   http://127.0.0.1:8765/api/spotify/callback
   ```
3. Copy your **Client ID** and paste it at `http://127.0.0.1:8765/` under **Settings → Controls → Spotify**.
4. Click **Connect Spotify** and authorize local access.

> Spotify credentials and tokens are stored strictly locally in `%APPDATA%\MiniDesk\` and never leave your machine except to communicate with Spotify's official API.

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Project Structure

```text
MiniDesk/
├── agent/
│   ├── PhoneBox.Agent/                 # Windows agent in C# / .NET 10
│   │   ├── Program.cs                  # Local HTTP/SSE server (localhost:8765 only)
│   │   ├── UsbLink.cs & AdbReverse.cs  # USB tunnel management via ADB
│   │   ├── WindowsNotificationMonitor.cs # Read-only Windows notification reader
│   │   ├── AudioControl.cs             # Core Audio volume & output routing
│   │   ├── MediaMonitor.cs             # WinRT media sessions + Spotify
│   │   ├── settings.html               # Local configuration panel
│   │   ├── config.default.json         # Clean default config template
│   │   └── minidesk.ico                # Multi-resolution vector icon
│   └── PhoneBox.Agent.Tests/           # Agent test suite
├── android/
│   └── app/src/main/
│       ├── java/.../MainActivity.kt    # WebView, USB bridge, haptics & notifications
│       ├── res/                        # MiniDesk adaptive app icons
│       └── assets/www/                 # Glass touch UI (HTML, CSS, JS, widgets)
├── docs/                               # Project SVG graphics & banners
├── tools/
│   └── make-icon.ps1                   # MiniDesk .ico icon generator
├── build-minidesk.ps1                  # Unified PC + APK build script
└── LICENSE                             # MIT License
```

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Privacy & Security

- **Localhost / USB only:** The agent binds strictly to `127.0.0.1:8765` and opens zero ports on your Wi-Fi or Ethernet LAN.
- **Zero unnecessary background traffic:** No weather API polling, no telemetry servers, and no automatic version checks.
- **Read-only Windows notification monitoring:** `WindowsNotificationMonitor` opens `wpndatabase.db` in `ReadOnly` mode without mutating OS state.
- **Isolated local config:** Personal configuration and tokens stay inside `%APPDATA%\MiniDesk\` outside the repository.

## Credits & License

MiniDesk is an independent derivative built upon the open-source foundation of [PhoneBox](https://github.com/ersinkoc/phonebox) (`v0.10.1`, by Ersin KOC), redesigned with its own identity, strict USB-only architecture, optimized Glass touch UI, native Windows notification monitor, and haptic/fluidity improvements.

Distributed under the **MIT License** — see [LICENSE](./LICENSE).

---

<p align="center">
  <sub>Maintained by <strong>Eduardo Parra Márquez</strong> (<a href="https://github.com/Eduardomqz21">@Eduardomqz21</a>) · <a href="https://www.lalolab.dev">www.lalolab.dev</a> · <a href="https://www.linkedin.com/in/eduardo-isaias-parra-m%C3%A1rquez-532667456">LinkedIn</a> · <a href="mailto:edy21_@outlook.com">edy21_@outlook.com</a></sub>
</p>
