<p align="center">
  <img src=".github/assets/icon.png" width="128" height="128" alt="KeyBrush">
</p>

<h1 align="center">KeyBrush</h1>

<p align="center">Lock your Mac's keyboard, mouse and trackpad while you clean them.</p>

<p align="center"><b>English</b> · <a href="docs/README.tr.md">Türkçe</a> · <a href="docs/README.de.md">Deutsch</a> · <a href="docs/README.es.md">Español</a> · <a href="docs/README.fr.md">Français</a> · <a href="docs/README.pt-BR.md">Português (Brasil)</a></p>

<p align="center"><img src=".github/assets/demo.gif" width="720" alt="KeyBrush lock screen on a MacBook"></p>

## What it does

- Locks the keyboard (including shortcuts, media and F-keys), the mouse and trackpad, and the Touch Bar on Macs that have one.
- Shows a lock screen: see-through blue, or fully black so dust is easy to see.
- Unlocks by itself after 15 seconds to 5 minutes. A lock always ends on its own.
- Unlock early: hold the mouse button, or Left ⌘ + Right ⌘, for 3 seconds. Touch ID is optional.
- Lives in the menu bar and in a small window. Can open at login and start a clean right away.
- Available in English, Turkish, German, Spanish, French and Portuguese (Brazil).

## Requirements

- macOS 15.6 or later, Apple Silicon Mac.
- One permission: **Accessibility** (macOS 15.6–26) or **Device Control and Data Access** (macOS 27). The first launch walks you through it.

## Install

Download the latest version from **[oemurlu.dev/keybrush](https://oemurlu.dev/keybrush/)**, open the DMG and drag KeyBrush to Applications. It is signed and notarized by Apple. New versions arrive through the app.

To build it yourself, open `KeyBrush.xcodeproj` in Xcode and run the **KeyBrush** scheme.

## Privacy

KeyBrush only uses its permission to stop keys and clicks during a clean. It does not read what you type or collect data. Its only network request is an update check, once a day. It never runs during a lock, sends no information about your Mac, and you can turn it off in Settings.

## License

MIT — see [LICENSE](LICENSE). Made by [@oemurlu](https://github.com/oemurlu).
