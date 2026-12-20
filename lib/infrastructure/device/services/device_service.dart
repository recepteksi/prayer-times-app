import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/enums/location_result_enum.dart';
import 'package:prayer_times_tv/domain/device/enums/scan_result_enum.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_location_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_scan_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/infrastructure/platform/browser_bridge.dart';
import 'package:prayer_times_tv/infrastructure/platform/platform_channel.dart';

/// The Android side over the method channel (MainActivity.kt), or the browser.
///
/// A TV that does not answer is taken as the defaults and "online": the board
/// must never wait on it. Computers and desktop/TV browsers ([usesPointer])
/// have a mouse, so they get the corner button and the control bar at start;
/// a browser on a phone or tablet is used by touch (Flutter web reads the OS
/// from the user agent), so it gets the phone layout.
@LazySingleton(as: DeviceInterface)
class DeviceService extends BaseService implements DeviceInterface {
  DeviceService(this._channel);

  final MethodChannel _channel;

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
  Future<String?> filesDir() =>
      guardOr(() => _channel.invokeMethod<String>('filesDir'), null);

  @override
  Future<DeviceStatusReadModel> status() async {
    if (kIsWeb) {
      return const DeviceStatusReadModel(
        autoStart: false,
        canOpen: true,
        homeMode: false,
        canInstall: true,
        version: PlatformChannel.webVersionName,
      );
    }
    return guardOr(_askStatus, DeviceStatusReadModel.unknown);
  }

  Future<DeviceStatusReadModel> _askStatus() async {
    final Map<String, Object?>? m = await _channel
        .invokeMapMethod<String, Object?>('status');
    if (m == null) return DeviceStatusReadModel.unknown;
    return DeviceStatusReadModel(
      autoStart: m['autoStart'] != false,
      canOpen: m['canOpen'] != false,
      homeMode: m['homeMode'] == true,
      canInstall: m['canInstall'] != false,
      version: m['version'] as String? ?? DeviceStatusReadModel.unknown.version,
      keepScreenOn: m['keepScreenOn'] != false,
      tvSleep: Duration(
        milliseconds: (m['tvSleepMs'] as num?)?.toInt() ?? ValueConstants.zero,
      ),
      selfUpdate: m['selfUpdate'] != false,
      lowRam: m['lowRam'] == true,
      tv: m['tv'] != false,
      canLocate: m['canLocate'] == true,
      store: AppStoreEnum.values.asNameMap()[m['store']] ?? AppStoreEnum.none,
    );
  }

  @override
  Future<DeviceLocationReadModel> location() async {
    if (kIsWeb) return DeviceLocationReadModel.unavailable;
    return guardOr(_askLocation, DeviceLocationReadModel.unavailable);
  }

  Future<DeviceLocationReadModel> _askLocation() async {
    final Map<String, Object?>? m = await _channel
        .invokeMapMethod<String, Object?>('location');
    final LocationResultEnum result = LocationResultEnum.values.firstWhere(
      (LocationResultEnum r) => r.name == m?['result'],
      orElse: () => LocationResultEnum.unavailable,
    );
    final num? latitude = m?['lat'] as num?;
    final num? longitude = m?['lon'] as num?;
    if (result != LocationResultEnum.found ||
        latitude == null ||
        longitude == null) {
      return DeviceLocationReadModel(
        result: result == LocationResultEnum.found
            ? LocationResultEnum.unavailable
            : result,
      );
    }
    return DeviceLocationReadModel(
      result: result,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }

  @override
  Future<String?> takeLink() async {
    if (kIsWeb) return null;
    return guardOr(() => _channel.invokeMethod<String>('takeLink'), null);
  }

  @override
  bool get canScan => !kIsWeb && _phoneBrowser;

  @override
  Future<DeviceScanReadModel> scan() async {
    if (!canScan) return DeviceScanReadModel.unavailable;
    return guardOr(_askScan, DeviceScanReadModel.unavailable);
  }

  Future<DeviceScanReadModel> _askScan() async {
    final Map<String, Object?>? m = await _channel
        .invokeMapMethod<String, Object?>('scanCode');
    final ScanResultEnum result = ScanResultEnum.values.firstWhere(
      (ScanResultEnum r) => r.name == m?['result'],
      orElse: () => ScanResultEnum.unavailable,
    );
    final Object? text = m?['text'];
    if (result == ScanResultEnum.found && text is String && text.isNotEmpty) {
      return DeviceScanReadModel(result: result, text: text);
    }
    return result == ScanResultEnum.found
        ? DeviceScanReadModel.unavailable
        : DeviceScanReadModel(result: result);
  }

  @override
  Future<bool> isOnline() async {
    if (kIsWeb) return BrowserBridge.online();
    return guardOr(
      () async => await _channel.invokeMethod<bool>('isOnline') ?? true,
      true,
    );
  }

  @override
  Future<void> run(DeviceActionEnum action) async {
    if (action == DeviceActionEnum.toggleFullScreen) {
      return guardSyncOr<void>(BrowserBridge.toggleFullScreen, null);
    }
    final (String method, Object? arg) = switch (action) {
      DeviceActionEnum.autoStartOn => ('setAutoStart', true),
      DeviceActionEnum.autoStartOff => ('setAutoStart', false),
      DeviceActionEnum.keepScreenOnOn => ('setKeepScreenOn', true),
      DeviceActionEnum.keepScreenOnOff => ('setKeepScreenOn', false),
      DeviceActionEnum.homeModeOn => ('setHomeMode', true),
      DeviceActionEnum.homeModeOff => ('setHomeMode', false),
      DeviceActionEnum.openOverlaySettings => ('openOverlaySettings', null),
      DeviceActionEnum.openOtherApps => ('openOtherApps', null),
      DeviceActionEnum.openDateSettings => ('openDateSettings', null),
      DeviceActionEnum.openSettings => ('openSettings', null),
      DeviceActionEnum.openInstallSettings => ('openInstallSettings', null),
      DeviceActionEnum.toggleFullScreen => ('toggleFullScreen', null),
    };
    await guardOr<void>(() => _channel.invokeMethod<void>(method, arg), null);
  }

  @override
  Future<void> rest(Duration wakeIn) async {
    if (kIsWeb) {
      return guardSyncOr<void>(() => BrowserBridge.rest(on: true), null);
    }
    await guardOr<void>(
      () => _channel.invokeMethod<void>('rest', wakeIn.inMilliseconds),
      null,
    );
  }

  @override
  Future<void> awake() async {
    if (kIsWeb) {
      return guardSyncOr<void>(() => BrowserBridge.rest(on: false), null);
    }
    await guardOr<void>(() => _channel.invokeMethod<void>('awake'), null);
  }

  @override
  void sendTexts(Map<String, String> texts) {
    if (kIsWeb) return;
    guardOr<void>(() => _channel.invokeMethod<void>('setTexts', texts), null);
  }

  @override
  Future<void> loadFonts() => guardOr<void>(BrowserBridge.loadFonts, null);
}
