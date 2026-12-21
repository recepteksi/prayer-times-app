/// What the menu can ask the TV (or the browser) to do: switch auto-start,
/// keeping the screen on or home mode, open one of the TV's settings screens, or toggle full screen in
/// the web version. [screenOffAllow]: Android's screen that lets the night rest
/// switch the screen off for real (once, when a rest is chosen; nothing when
/// already allowed); [screenOffRelease] gives that power back (no rest chosen).
enum DeviceActionEnum {
  autoStartOn,
  autoStartOff,
  keepScreenOnOn,
  keepScreenOnOff,
  homeModeOn,
  homeModeOff,
  openOverlaySettings,
  openOtherApps,
  openDateSettings,
  openSettings,
  openInstallSettings,
  toggleFullScreen,
  screenOffAllow,
  screenOffRelease,
}
