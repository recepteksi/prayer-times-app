import 'package:prayer_times_tv/core/constants/failure_message_key.dart';

/// The line the menu shows after an action: a times download (running,
/// saved, already up to date, failed), an update check (running, not set up,
/// up to date, installing, waiting for the install permission, blocked,
/// newer in the app store, the store could not be opened, failed while
/// offline, failed while online), a place
/// change (downloading, changed, needs internet), or "use
/// my location" (locating, already there, permission denied, location off,
/// no position, no district near), or a background photo (downloading,
/// failed, all deleted, the list being read again). [ofLocation] names the
/// line for a failed "use my location".
enum BoardMessageEnum {
  downloading,
  daysSaved,
  alreadyUpToDate,
  downloadFailed,
  checkingUpdate,
  updateNotConfigured,
  appUpToDate,
  updateInstalling,
  updateNeedsPermission,
  updateBlocked,
  updateInStore,
  storeNotOpened,
  updateFailed,
  updateCheckFailed,
  placeDownloading,
  placeChanged,
  placeNeedsInternet,
  locating,
  locationSame,
  locationDenied,
  locationOff,
  locationFailed,
  locationOutside,
  backgroundDownloading,
  backgroundFailed,
  backgroundsCleared,
  backgroundsUpdating;

  static BoardMessageEnum ofLocation(String key) => switch (key) {
    FailureMessageKey.locationDenied => locationDenied,
    FailureMessageKey.locationOff => locationOff,
    FailureMessageKey.locationOutside => locationOutside,
    _ => locationFailed,
  };
}
