# Helix 2.0

Original Lock Screen customization tweak for iOS 15 rootless (Dopamine + ElleKit).
**Status: 1.0.0 has not been compiled or run on a device.**

## Features
Custom clock (font, weight, size, stretch, color, gradient, 12/24 h), widgets (battery, weather,
date, storage, RAM, photo, note) in three sizes, glass styling, per-profile wallpaper,
profiles, long-press editor, Settings pane.

## Not included
Calendar events, depth effect, and replacing Apple's own wallpaper gallery: these need
integrations that have not been verified on iOS 15.6.

## Hooks
`SBFLockScreenDateView -layoutSubviews` and `CSCoverSheetViewController -viewWillAppear:/-viewDidDisappear:`.
Each is initialised only if the class exists. Verify behaviour on the device.

## Recovery
- Three short-lived SpringBoard launches disable Helix (reset in Settings).
- Create the file `/var/mobile/Library/Helix/disable` to keep it off.
- Or remove the package in Safe Mode.

## Build
Push to `main`; download `helix2-deb` from the Actions run.
