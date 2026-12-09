/// What the menu can ask the TV (or the browser) to do: switch auto-start,
/// keeping the screen on or home mode, open one of the TV's settings screens, or toggle full screen in
/// the web version.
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
}
