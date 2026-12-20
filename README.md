# CarPlay Dashboard for iPhone & iPad (SwiftUI)

A native SwiftUI CarPlay-style dashboard built for **iOS 17+ / iPadOS 17+** in landscape mode.

## Features
- **Persistent CarPlay Dock**: Live clock, 5G & battery indicators, pinned quick-launch apps, Dashboard/App Grid switcher, and Left/Right-hand drive dock positioning.
- **Split-Screen Dashboard**: Real **MapKit** view with turn-by-turn banner, Quick Destinations, and Now Playing widget.
- **Full-Screen Apps**: Maps (MapKit), Music (Now Playing + Up Next), Phone (Favorites, Keypad, Active Call), Messages (with `AVSpeechSynthesizer` Siri read-aloud), Calendar (one-tap Navigate), Settings (Dark/Light mode, Wallpapers, Driver Side), and Siri overlay.

## Running in Xcode (macOS)

### Option A: One-command with XcodeGen
```bash
brew install xcodegen
cd CarPlayDashboard
xcodegen generate
open CarPlayDashboard.xcodeproj
```

### Option B: Manual Xcode Project
1. Open **Xcode** → **File → New → Project → iOS App** (Interface: **SwiftUI**, Language: **Swift**, Deployment Target: **iOS 17.0+**).
2. Delete the default `ContentView.swift` and `*App.swift`.
3. Drag the `Sources/` folder into your Xcode project (check **Copy items if needed**).
4. In **Target → General → Deployment Info**:
   - Check **iPhone** and **iPad**.
   - Under **Device Orientation**, keep **Landscape Left** and **Landscape Right** checked for the authentic CarPlay layout.
5. Select an **iPhone** or **iPad** simulator (or your physical device) and press **Run (⌘R)**.
