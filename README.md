<div align="center">
  <img src="logo.png" alt="Pomo Logo" width="88" />
  <h1>Pomo</h1>
  <p>A distraction-free, AMOLED-dark native macOS Pomodoro timer designed for sustained deep work and study sessions.</p>
  <p><sub>Version 2.3.8 · macOS 14.0+</sub></p>
</div>

---

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Why Pomo Helps You Focus (Long-Term Practice)](#why-pomo-helps-you-focus-long-term-practice)
- [Keyboard Shortcuts](#keyboard-shortcuts)
- [Installation & How to Run](#installation--how-to-run)
- [Creating a Release DMG](#creating-a-release-dmg)
- [Project Structure](#project-structure)
- [License](#license)
- [Credits](#credits)

---

## Overview

**Pomo** is a lightweight native macOS productivity application built with SwiftUI and AppKit. When idle, it presents a calm, pure-black (`#000000`) interface focused around a single countdown ring with rolling numeric digits. Once you start a session, Pomo glides smoothly into a compact, frosted-glass floating pill (`NSVisualEffectView`) that stays above your workspace, snaps cleanly to any of the four screen corners, and keeps running across focus and break loops without getting in your way.

When a session finishes, Pomo triggers an unmissable full-screen pulsing transition cue (**BREAK TIME** or **FOCUS TIME**) across all connected displays and active macOS Spaces—including over full-screen apps—until you explicitly acknowledge it by clicking **OK** (or pressing **Return** / **Esc**).

---

## Key Features

- **Continuous Focus & Break Loop**: Automatically cycles between 25-minute **Focus** sessions and 5-minute **Break** sessions using `Date`-based deadline tracking for accurate timing even across system sleep or background activity.
- **AMOLED Dark Interface**: Pure `#000000` background, `#0B0B0D` surface cards, crisp `#F5F2EA` monospaced rolling-digit typography, `#E96D38` focus accent, and `#65866B` break accent.
- **Animated Frosted-Glass Floating Pill**: Starting the timer smoothly collapses the main window into a translucent, non-activating `NSPanel` pill displaying a live mini progress ring, countdown, **Pause**, and **Skip** controls.
- **Corner-Sticky Dragging & Double-Click Expand**: Drag the floating pill anywhere on screen and release to snap with a smooth cubic ease-out glide to the nearest of the four screen corners; double-click the pill at any time to smoothly expand back to the full window without pausing.
- **Full-Screen Space-Aware Transition Flash**: When a session ends, a non-activating `NSPanel` overlay alerts you across all displays and all macOS Spaces—including over third-party full-screen apps—and stays visible until you click **OK**.
- **Native macOS Notifications & Shortcuts**: Sends system notifications via `UserNotifications` and supports both single-key shortcuts and native macOS `Command` menu bar shortcuts.

---

## Why Pomo Helps You Focus (Long-Term Practice)

### Immediate Focus Benefits

- **Lowers Activation Friction**: Committing to a bounded 25-minute interval feels manageable even on difficult tasks, making it easier to start immediately instead of procrastinating.
- **Eliminates Window Clutter**: Automatically collapsing into a small corner pill removes the full timer window from your field of view, letting your editor, notes, or reading material occupy your attention.
- **Enforces Clean Mode Transitions**: A passive notification banner is easy to ignore mid-thought. A full-screen **BREAK TIME** / **FOCUS TIME** cue requiring an explicit **OK** click creates a clear psychological boundary between deep work and rest.

### Why It Works Long Term

- **Prevents Cognitive Burnout**: Working continuously without structured pauses degrades attention quality over multi-hour study or engineering days. Regular 5-minute breaks give working memory time to reset before fatigue compounds.
- **Builds Repeatable Rhythm**: Continuous automatic looping turns deep work into a predictable cadence rather than something driven by short-lived motivation spikes.
- **Protects Physical & Visual Health**: Scheduled breaks prompt regular posture shifts, hydration, and eye rest away from dense text, keeping daily output sustainable across weeks and months.

---

## Keyboard Shortcuts

| Action                         | Shortcut                                   | Notes                                   |
| ------------------------------ | ------------------------------------------ | --------------------------------------- |
| Start / Pause                  | `Space` or `Cmd + P`                       | Works in full window and focused pill   |
| Reset Session                  | `R` or `Cmd + R`                           | Resets current session timer            |
| Skip Session                   | `S` or `Cmd + S`                           | Switches immediately to Focus or Break  |
| Dismiss Transition Flash       | `Return` or `Esc`                          | Equivalent to clicking **OK**           |
| Minimize / Hide / Close / Quit | `Cmd + M`, `Cmd + H`, `Cmd + W`, `Cmd + Q` | Standard macOS window and app shortcuts |

---

## Installation & How to Run

### Option 1: Install from Release DMG (Recommended for Users)

1. Download the latest `Pomo.dmg` from the [GitHub Releases](https://github.com/rishis26/pomodoro_timer/releases) page.
2. Double-click `Pomo.dmg` to mount the disk image.
3. Drag **Pomo.app** into your **Applications** folder.
4. Launch **Pomo** from Spotlight or `/Applications`.
   - If macOS warns that the app is from an unidentified developer on first launch, open **System Settings > Privacy & Security** and click **Open Anyway** (or right-click `Pomo.app` in Finder and choose **Open**).

### Option 2: Run in Xcode (From Source)

**Requirements:** macOS 27.0 SDK (Apple Silicon / Mac), Xcode 26/27+ (or Xcode Beta).

1. Clone the repository:
   ```zsh
   git clone https://github.com/rishis26/pomodoro_timer.git
   cd pomodoro_timer
   ```
2. Open the Xcode project:
   ```zsh
   open -a /Applications/Xcode-beta.app pomodoro_timer.xcodeproj
   ```
   _(Replace `/Applications/Xcode-beta.app` with `/Applications/Xcode.app` if you are using the standard Xcode release.)_
3. Select the **`pomodoro_timer`** scheme and **`My Mac`** as the run destination.
4. Press **`Cmd + R`** to build and run.

### Option 3: Build and Run from the Terminal (CLI)

1. Point `DEVELOPER_DIR` to your Xcode installation (or set it globally once via `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`), then build and launch:

   ```zsh
   DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer xcodebuild \
     -project pomodoro_timer.xcodeproj \
     -scheme pomodoro_timer \
     -configuration Debug \
     -destination 'platform=macOS' \
     -derivedDataPath ./build \
     build

   open ./build/Build/Products/Debug/Pomo.app
   ```

---

## Creating a Release DMG

Run the included packaging script to build a Release `.app` and package `./dist/Pomo.dmg`:

```zsh
./scripts/build_dmg.sh
```

Or run the steps manually:

```zsh
# 1. Build the Release app bundle
DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer xcodebuild \
  -project pomodoro_timer.xcodeproj \
  -scheme pomodoro_timer \
  -configuration Release \
  -destination 'platform=macOS' \
  -derivedDataPath ./build \
  clean build

# 2. Stage Pomo.app and an Applications symlink
rm -rf ./dist && mkdir -p ./dist/dmg_root
cp -R ./build/Build/Products/Release/Pomo.app ./dist/dmg_root/
ln -s /Applications ./dist/dmg_root/Applications

# 3. Create compressed DMG
hdiutil create \
  -volname "Pomo" \
  -srcfolder ./dist/dmg_root \
  -ov -format UDZO \
  ./dist/Pomo.dmg
```

Upload `./dist/Pomo.dmg` to a new tag on [GitHub Releases](https://github.com/rishis26/pomodoro_timer/releases).

---

## Project Structure

```text
pomodoro_timer/
├── .github/workflows/release.yml               # GitHub Actions Release DMG workflow
├── logo.png                                    # Source logo graphic
├── README.md
├── scripts/
│   └── build_dmg.sh                            # Release build & Pomo.dmg packaging script
├── pomodoro_timer.xcodeproj/                   # Xcode project configuration
└── pomodoro_timer/
    ├── Assets.xcassets/                        # AppIcon.appiconset & Logo.imageset
    ├── PomoApp.swift                           # App entry point & native macOS menu commands
    ├── ContentView.swift                       # Main AMOLED layout & state coordination
    ├── Theme.swift                             # Color palette & visual design tokens
    ├── TimerViewModel.swift                    # Deadline-based countdown & cycle engine
    ├── NotificationManager.swift               # macOS UNUserNotificationCenter integration
    └── Views/
        ├── HeaderView.swift                    # App logo, title, and session indicator
        ├── TimerRingView.swift                 # Circular countdown progress ring
        ├── SessionInfoView.swift               # Current & next session metadata bar
        ├── TimerControlsView.swift             # Start/Pause, Reset, and Skip controls
        ├── StatusView.swift                    # Live status footer
        ├── FloatingPillView.swift              # Frosted-glass floating pill UI
        ├── WindowControllerView.swift          # NSPanel pill manager, transitions & corner snap
        └── FullScreenFlashController.swift     # Non-activating multi-Space completion flash
```

---

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

---

## Credits

Created and maintained solely by **Rishi Shah** ([`@rishis26`](https://github.com/rishis26)).

All design, implementation, and direction for **Pomo** belong to **Rishi Shah**.
