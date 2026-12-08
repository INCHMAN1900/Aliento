# Aliento

Aliento is a lightweight, native macOS utility that lets you clear all on-screen notifications with a single keyboard shortcut—without moving your mouse.

## Features

- **One-Shortcut Notification Clearing**: Dismiss all macOS notification banners, alerts, and stacks instantly via Accessibility actions using **Command + Escape** *(configurable)*—no mouse simulation required.
- **FaceTime Call Shortcut**: Assign a global shortcut to answer incoming FaceTime call notifications directly from the keyboard, or dismiss them with your clear-notifications shortcut.
- **Sound Feedback**: Optionally play a system sound once all notifications are cleared.
- **Optional Menu Bar Icon**: Run completely out of sight as a background utility, or show a menu bar icon for quick access to clearing notifications, settings, and updates.
- **Automatic Updates**: Built-in Sparkle update checking via GitHub Releases.

## Requirements

- macOS 13.0 or later
- Accessibility permission (**System Settings → Privacy & Security → Accessibility**)

## Build from Source

```bash
git clone https://github.com/INCHMAN1900/Aliento.git
cd Aliento
open Aliento.xcodeproj
```

Select the `Aliento` scheme in Xcode and build/run (`⌘R`).

## License

Aliento is released under the [MIT License](LICENSE).
