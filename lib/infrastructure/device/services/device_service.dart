import 'package:app_host/app_host.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:open_on_wake/open_on_wake.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/enums/location_result_enum.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_location_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/infrastructure/platform/browser_bridge.dart';
import 'package:prayer_times_tv/infrastructure/platform/web_version.dart';
import 'package:rough_location/rough_location.dart';
import 'package:screen_rest/screen_rest.dart';
import 'package:self_update/self_update.dart';

/// The device through our plugins (`app_host`, `open_on_wake`, `screen_rest`,
/// `self_update`, `rough_location`), or the browser.
///
/// A TV that does not answer is taken as the defaults and "online": the board
/// must never wait on it. The plugins are asked together, so the board knows
/// soon what it runs on, and apart, so one that fails cannot make a phone look
/// like a TV (1.10.3). Computers and desktop/TV browsers ([usesPointer]) have a
/// mouse, so they get the corner button and the control bar at start; a browser
/// on a phone or tablet is used by touch (Flutter web reads the OS from the
/// user agent), so it gets the phone layout.
///
/// [rest] is for Android only: `screen_rest` could switch a Mac's display off
/// too, and a Mac is not the board's to darken. So is the position: the plugin
/// could ask on iPhones and Macs too, which the app has not offered so far. The screen goes off
/// [_screenOffAfter] later: time to read "back at 05:12" on the black.
@LazySingleton(as: DeviceInterface)
class DeviceService extends BaseService implements DeviceInterface {
  static const String _watchNotice = 'watchNotice';
  static const String _watchChannel = 'watchChannel';
  static const String _homeChooser = 'homeChooser';
  static const String _screenOffExplain = 'screenOffExplain';

  static const Duration _screenOffAfter = Duration(seconds: 8);

  Map<String, String> _texts = const <String, String>{};

  String _text(String key) => _texts[key] ?? CharConstants.empty;

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  bool get isWeb => kIsWeb;

  @override
  bool get usesPointer =>
      (kIsWeb && !_phoneBrowser) ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux;

  bool get _phoneBrowser =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  bool get fullScreen => kIsWeb && BrowserBridge.fullScreen();

  @override
  Future<String?> filesDir() => guardOr(AppHost.filesDir, null);

  @override
  Future<DeviceStatusReadModel> status() async {
    if (kIsWeb) {
      return const DeviceStatusReadModel(
        autoStart: false,
        canOpen: true,
        homeMode: false,
        canInstall: true,
        version: WebVersion.name,
      );
    }
    return guardOr(_askStatus, DeviceStatusReadModel.unknown);
  }

  Future<DeviceStatusReadModel> _askStatus() async {
    final (
      HostInfo host,
      OpenOnWakeStatus? start,
      bool homeMode,
      ({bool byApp, bool canInstall})? update,
      bool screenOffMissing,
      bool canLocate,
    ) = await (
      guardOr(AppHost.info, const HostInfo()),
      guardOr<OpenOnWakeStatus?>(OpenOnWake.status, null),
      guardOr(HomeMode.enabled, false),
      guardOr<({bool byApp, bool canInstall})?>(SelfUpdate.status, null),
      guardOr(_screenOffMissing, false),
      guardOr(_canLocate, false),
    ).wait;
    if (host.id.isEmpty) return DeviceStatusReadModel.unknown;
    return DeviceStatusReadModel(
      autoStart: host.isTv && (start?.enabled ?? true),
      canOpen: start == null || !start.supported || start.allowed,
      homeMode: homeMode,
      canInstall: update?.canInstall ?? false,
      version: host.version,
      keepScreenOn: host.keepsScreenOn,
      tvSleep: host.sleepsAfter,
      selfUpdate: update?.byApp ?? false,
      lowRam: host.lowRam,
      screenOffMissing: host.isTv && screenOffMissing,
      tv: host.isTv,
      canLocate: canLocate,
      store: !_android
          ? AppStoreEnum.apple
          : update?.byApp ?? true
          ? AppStoreEnum.none
          : AppStoreEnum.play,
    );
  }

  Future<bool> _canLocate() async =>
      _android && await RoughLocation.available();

  Future<bool> _screenOffMissing() async =>
      (await ScreenRest.support()).screenOff == RestAbility.needsPermission;

  @override
  Future<DeviceLocationReadModel> location() =>
      guardOr(_askLocation, DeviceLocationReadModel.unavailable);

  Future<DeviceLocationReadModel> _askLocation() async {
    final LocationAnswer here = await RoughLocation.find();
    final double? latitude = here.latitude;
    final double? longitude = here.longitude;
    if (latitude == null || longitude == null) {
      return DeviceLocationReadModel(
        result: switch (here.result) {
          LocationResult.denied => LocationResultEnum.denied,
          LocationResult.off => LocationResultEnum.off,
          LocationResult.found ||
          LocationResult.unavailable => LocationResultEnum.unavailable,
        },
      );
    }
    return DeviceLocationReadModel(
      result: LocationResultEnum.found,
      latitude: latitude,
      longitude: longitude,
    );
  }

  @override
  Future<String?> takeLink() async {
    final String? link = await guardOr(AppHost.takeLink, null);
    return link != null && link.startsWith(RemoteRules.appLink) ? link : null;
  }

  @override
  bool get canScan =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  Future<bool> isOnline() async {
    if (kIsWeb) return BrowserBridge.online();
    return guardOr(AppHost.isOnline, true);
  }

  @override
  Future<void> run(DeviceActionEnum action) =>
      guardOr<void>(() => _act(action), null);

  Future<void> _act(DeviceActionEnum action) => switch (action) {
    DeviceActionEnum.autoStartOn => OpenOnWake.enable(
      text: _text(_watchNotice),
      channelName: _text(_watchChannel),
    ),
    DeviceActionEnum.autoStartOff => OpenOnWake.disable(),
    DeviceActionEnum.keepScreenOnOn => AppHost.keepScreenOn(on: true),
    DeviceActionEnum.keepScreenOnOff => AppHost.keepScreenOn(on: false),
    DeviceActionEnum.homeModeOn => HomeMode.set(
      enabled: true,
      chooserTitle: _text(_homeChooser),
    ),
    DeviceActionEnum.homeModeOff => HomeMode.set(
      enabled: false,
      chooserTitle: _text(_homeChooser),
    ),
    DeviceActionEnum.openOverlaySettings => OpenOnWake.requestPermission(),
    DeviceActionEnum.openOtherApps => HomeMode.leave(
      chooserTitle: _text(_homeChooser),
    ),
    DeviceActionEnum.openDateSettings => AppHost.openSettings(date: true),
    DeviceActionEnum.openSettings => AppHost.openSettings(),
    DeviceActionEnum.openInstallSettings => SelfUpdate.requestPermission(),
    DeviceActionEnum.toggleFullScreen => Future<void>.sync(
      BrowserBridge.toggleFullScreen,
    ),
    DeviceActionEnum.screenOffAllow => ScreenRest.requestScreenOff(
      explanation: _text(_screenOffExplain),
    ),
    DeviceActionEnum.screenOffRelease => _releaseScreenOff(),
  };

  Future<void> _releaseScreenOff() async {
    await ScreenRest.cancel();
    await ScreenRest.releaseScreenOff();
  }

  @override
  Future<void> rest(Duration wakeIn) async {
    if (kIsWeb) {
      return guardSyncOr<void>(() => BrowserBridge.rest(on: true), null);
    }
    if (!_android || wakeIn <= _screenOffAfter) return;
    await guardOr<void>(
      () => ScreenRest.rest(wakeIn, screenOffAfter: _screenOffAfter),
      null,
    );
  }

  @override
  Future<void> awake() async {
    if (kIsWeb) {
      return guardSyncOr<void>(() => BrowserBridge.rest(on: false), null);
    }
    if (_android) await guardOr<void>(ScreenRest.interrupt, null);
  }

  @override
  void sendTexts(Map<String, String> texts) {
    _texts = texts;
    guardOr<void>(
      () => OpenOnWake.describe(
        text: _text(_watchNotice),
        channelName: _text(_watchChannel),
      ),
      null,
    );
  }

  @override
  Future<void> loadFonts() => guardOr<void>(BrowserBridge.loadFonts, null);
}
