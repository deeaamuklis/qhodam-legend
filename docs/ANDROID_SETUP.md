# Android Import & Setup Guide

## Importing in Godot 4 Android Editor (On Your Phone)
1. Install **Godot 4.3+** (or newer 4.x) from Google Play or the official Godot releases page.
2. Download or clone this repository to your phone's storage (for example, inside `Documents/qhodam-legend/`):
   - Via Git client (Termux / Git app): `git clone https://github.com/deeaamuklis/qhodam-legend.git`
   - Or download ZIP from GitHub and extract it.
3. Open **Godot Android Editor** and grant storage access if prompted.
4. Tap **Import** → **Browse** → select `qhodam-legend/project.godot`.
5. Tap **Import & Edit**.
6. Wait for Godot to finish scanning scripts and scenes (no external asset downloads required).
7. Tap the **Play (▶)** button in the top-right corner to run Qhodam Legend in portrait mode.

## Project Settings Pre-Configured for Android
- **Renderer:** `mobile`
- **Viewport:** `720 × 1280` (9:16 Portrait)
- **Handheld Orientation:** `1` (Portrait)
- **Stretch Mode:** `canvas_items` / Aspect: `expand`
- **Touch Emulation:** Both `emulate_touch_from_mouse` and `emulate_mouse_from_touch` enabled
- **Texture Compression:** ETC2/ASTC enabled (`import_etc2_astc=true`)

## Exporting an APK (Desktop Godot)
1. Install the Android SDK, OpenJDK 17, and Godot 4 Export Templates.
2. In **Project → Export**, add an **Android** preset.
3. Enable `arm64-v8a` architecture.
4. Set package name (e.g. `com.qhodamlegend.game`).
5. Click **Export Project** to build a debug or release APK.

> **Note:** On-device Android testing has **not** yet been performed in this build environment because neither Godot nor an Android device was available. Please test controls, UI safe areas (notches), and framerate on your target phone.
