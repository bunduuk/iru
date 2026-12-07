# Iru

A tiny Mac menu bar app that puts your Mac to sleep, or shuts it down, when a timer runs out. Start something playing, pick a time, and drift off.

<p align="center">
  <img src="docs/screenshots/sleep.png" width="260" alt="Iru set to Sleep, with 30, 60 and 90 minute presets">
  <img src="docs/screenshots/counting-down.png" width="260" alt="Iru counting down to sleep">
  <img src="docs/screenshots/shut-down.png" width="260" alt="Iru set to Shut Down">
</p>

## Features

- Lives in the menu bar, with the time left next to the moon icon
- 30, 60 and 90 minute presets, or any custom time up to 24 hours (it remembers the last one)
- Sleep or Shut Down, chosen before you start (cancel the timer to change it)
- Cancel or add 15 minutes at any time
- A warning one minute before the end, in case you're still awake
- Keeps the Mac from idle-sleeping while it counts down
- Cancels itself if you put the Mac to sleep yourself
- **⌃⌥⌘S** from any app starts a timer with the last time you used, or cancels the running one
- Optionally fades the volume out over the last minute, and puts it back afterwards
- A Launch at Login switch

## Requirements

macOS 14 Sonoma or later.

## Install

Download `Iru.zip` from the latest release, unzip it and move **Iru** into Applications.

The app isn't signed with an Apple Developer ID, so the first time you open it, right-click it and choose **Open**, or allow it in **System Settings > Privacy & Security**.

To start it automatically, turn on **Launch at login** in Iru's menu.

## Volume fade

Turn on **Fade out volume in the last minute** and the volume slides down to zero as the timer ends, so whatever's playing drifts off with you. It comes back to its old level if you cancel, add time, or wake the Mac. After a Shut Down, it comes back the next time Iru opens, so the fade works best with **Launch at login** on.

## Shut Down permission

The first time you use **Shut Down**, macOS asks to let Iru control **System Events**. Click **Allow**. You can change this later in **System Settings > Privacy & Security > Automation**.

An app with unsaved work can still stop a shutdown, so save your work first.

## Build from source

Open `Iru.xcodeproj` in Xcode and press **⌘R**.

## Credits

Iru is designed and directed by bunduuk. Most of the code was written by [Claude](https://www.anthropic.com/claude) (Anthropic), working from bunduuk's requirements, with every build tested by hand on a Mac.

The handwriting font is [Caveat](https://fonts.google.com/specimen/Caveat) by Impallari Type, used under the SIL Open Font License (see `Iru/Caveat-OFL.txt`).

## Licence

[MIT](LICENSE) © 2026 bunduuk
