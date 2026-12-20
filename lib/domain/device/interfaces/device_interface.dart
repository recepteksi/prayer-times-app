import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_location_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_scan_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';

/// The platform under the board: the Android TV side (a method channel) or
/// the browser.
///
/// [isWeb] is the browser version; [filesDir] the app's private folder (null
/// without storage). [status] and [isOnline] never fail — a TV that does not
/// answer gives [DeviceStatusReadModel.unknown] and "online". [fullScreen] is
/// the browser's full-screen state. [sendTexts] hands the Android side its
/// words (notification, launcher chooser). [loadFonts] fetches the browser's
/// fonts before the first frame (nothing elsewhere; a failure keeps the
/// fallback font). [location] asks the phone where it is (the permission
/// dialog first, when needed). [takeLink] gives, once, a TV's pairing link
/// that opened the app (`prayertimes://pair/…`; null when there is none, on
/// the web and on a Mac). [scan] reads a TV's QR with the phone's camera inside
/// the app; only the Android and iPhone/iPad apps can ([canScan]). [rest] lets a TV sleep at night: the board stops
/// holding the screen on and dims it, and Android wakes the screen and opens
/// the board again after [rest]'s `wakeIn` (an inexact alarm, a few minutes
/// late at most); [awake] undoes it at once. Both do nothing off Android.
/// None of them throws.
abstract interface class DeviceInterface {
  bool get isWeb;

  bool get usesPointer;

  bool get fullScreen;

  Future<String?> filesDir();

  Future<DeviceStatusReadModel> status();

  Future<bool> isOnline();

  Future<void> run(DeviceActionEnum action);

  void sendTexts(Map<String, String> texts);

  Future<void> loadFonts();

  Future<DeviceLocationReadModel> location();

  Future<String?> takeLink();

  bool get canScan;

  Future<DeviceScanReadModel> scan();
  Future<void> rest(Duration wakeIn);
  Future<void> awake();
}
