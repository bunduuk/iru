# Iru 0.2.0

_Released 7 December 2026. Tag `v0.2.0`._

Iru now remembers your times, starts with your Mac, has a keyboard shortcut, and can fade the sound out as you drift off.

## New

- **Keyboard shortcut.** Press **⌃⌥⌘S** (Control-Option-Command-S) in any app to start a timer with the last time you used, or to cancel the one that's running. A short notice at the top of the screen confirms what happened. It needs no extra permission.
- **Volume fade.** Turn on **Fade out volume in the last minute** and the volume slides down to zero as the timer ends. It goes back to its old level if you cancel, add 15 minutes, or wake the Mac. After a Shut Down it comes back the next time Iru opens. It's off until you turn it on.
- **Launch at login.** A switch in the menu. If macOS asks, allow Iru in **System Settings > General > Login Items**. If you added Iru there by hand before, you can remove that entry and use the switch instead.
- **Remembers your time.** The custom time box keeps the last time you typed, and the shortcut uses the last time you started.

## Changed

- The Xcode project, target and source files are now called Iru (they were still called SleepTimer). This only matters if you build Iru yourself: open `Iru.xcodeproj`.
- The `v0.2.0` tag points at the exact code in the download. (The `v0.1.0` tag was from just before the 5 December fix.)

## Install

1. Download **Iru.zip** below and unzip it.
2. Quit Iru if it's running (click the moon, then **Quit**).
3. Move **Iru** into your Applications folder, replacing the old one.
4. The app isn't signed with an Apple Developer ID, so the first time, right-click it and choose **Open**, or allow it in **System Settings > Privacy & Security**.

## Good to know

- The first time you use **Shut Down**, macOS asks to let Iru control **System Events**. Click **Allow**.
- An app with unsaved work can still stop a shutdown, so save your work first.
- Some outputs, such as HDMI displays, have no volume control, so the fade has nothing to change there.
- Needs macOS 14 Sonoma or later. Runs natively on Apple Silicon and Intel Macs.
