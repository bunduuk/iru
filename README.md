# Iru

A tiny Mac menu bar app that puts your Mac to sleep, or shuts it down, when a timer runs out. Start something playing, pick a time, and drift off.

<p align="center">
  <img src="docs/screenshots/sleep.png" width="260" alt="Iru set to Sleep, with 30, 60 and 90 minute presets">
  <img src="docs/screenshots/counting-down.png" width="260" alt="Iru counting down to sleep">
  <img src="docs/screenshots/shut-down.png" width="260" alt="Iru set to Shut Down">
</p>

## Features

- Lives in the menu bar, with the time left next to the moon icon
- 30, 60 and 90 minute presets, or any custom time up to 24 hours
- Sleep or Shut Down, chosen before you start (cancel the timer to change it)
- Cancel or add 15 minutes at any time
- A warning one minute before the end, in case you're still awake
- Keeps the Mac from idle-sleeping while it counts down
- Cancels itself if you put the Mac to sleep yourself

## Requirements

macOS 14 Sonoma or later.

## Install

Download `Iru.zip` from the latest release, unzip it and move **Iru** into Applications.

The app isn't signed with an Apple Developer ID, so the first time you open it, right-click it and choose **Open**, or allow it in **System Settings > Privacy & Security**.

To start it automatically, add it in **System Settings > General > Login Items**.

## Shut Down permission

The first time you use **Shut Down**, macOS asks to let Iru control **System Events**. Click **Allow**. You can change this later in **System Settings > Privacy & Security > Automation**.

An app with unsaved work can still stop a shutdown, so save your work first.

## Build from source

Open `SleepTimer.xcodeproj` in Xcode and press **⌘R**.

## Credits

Iru is designed and directed by bunduuk. Most of the code was written by [Claude](https://www.anthropic.com/claude) (Anthropic), working from bunduuk's requirements, with every build tested by hand on a Mac.

The handwriting font is [Caveat](https://fonts.google.com/specimen/Caveat) by Impallari Type, used under the SIL Open Font License (see `SleepTimer/Caveat-OFL.txt`).

## Licence

[MIT](LICENSE) © 2026 bunduuk
