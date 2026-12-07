# Iru 0.1.0

_Released 5 December 2026. Tag `v0.1.0`._

The first release of Iru, a tiny menu bar app that puts your Mac to sleep, or shuts it down, when a timer runs out. Start something playing, pick a time, and drift off.

<p align="center">
  <img src="https://raw.githubusercontent.com/bunduuk/iru/main/docs/screenshots/sleep.png" width="260" alt="Iru set to Sleep">
  <img src="https://raw.githubusercontent.com/bunduuk/iru/main/docs/screenshots/counting-down.png" width="260" alt="Iru counting down to sleep">
</p>

## What's in it

- A moon icon in the menu bar, with the time left next to it while a timer runs
- 30, 60 and 90 minute presets, or any custom time up to 24 hours
- Choose **Sleep** or **Shut Down** before you start (cancel the timer to change it)
- **Cancel** or **+15 Minutes** at any time
- A warning window one minute before the end, in case you're still awake
- Keeps the Mac from idle-sleeping during the countdown (the screen can still turn off)
- Cancels the timer if you put the Mac to sleep yourself, for example by closing the lid
- Only one copy runs at a time
- A dark design with handwritten notes that gently animate, and pause when the menu is closed

## Install

1. Download **Iru.zip** below and unzip it.
2. Move **Iru** into your Applications folder.
3. The app isn't signed with an Apple Developer ID, so the first time, right-click it and choose **Open**, or allow it in **System Settings > Privacy & Security**.

To start Iru automatically, add it in **System Settings > General > Login Items**.

## Good to know

- The first time you use **Shut Down**, macOS asks to let Iru control **System Events**. Click **Allow**.
- An app with unsaved work can still stop a shutdown, so save your work first.
- Needs macOS 14 Sonoma or later. Runs natively on Apple Silicon and Intel Macs.

**Updated 5 December:** the download now includes a fix where switching between Sleep and Shut Down during a countdown changed what the running timer would do. The choice is now locked once a timer starts. If you downloaded Iru earlier today, download it again.
