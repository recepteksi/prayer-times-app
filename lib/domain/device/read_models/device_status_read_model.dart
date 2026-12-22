import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';

/// What the TV reports about the app: [autoStart] on, [canOpen] (may open
/// itself from the background, Android 10+), [homeMode] (the board is the
/// launcher), [canInstall] ("install unknown apps", needed for updates),
/// [keepScreenOn] (the board keeps the screen lit, default on), [tvSleep] (the
/// TV's own "turn off after no remote use" timer, which Android 11+ applies
/// even then; [Duration.zero] = none), [selfUpdate] (the app updates itself
/// from Drive; false for a Google Play copy, which Play updates), [tv] (a
/// television; false = a phone or tablet, which gets an ordinary mobile app:
/// no auto-start, home mode or TV rows, system bars shown, Back leaves),
/// [canLocate] (the device has a location service: the board asks for its
/// position once at start and offers "use my location"), the [store] the
/// copy came from (Google Play / App Store: the menu offers the store's
/// update), the installed [version] and [lowRam] (Android says it is a
/// low-memory device or it has under 2 GB: the board keeps a small image
/// cache, as on a 1 GB TV). [screenOffMissing]: a rest could switch the screen
/// off, but nobody allowed it on this TV yet. [unknown]
/// holds until the TV answers.
final class DeviceStatusReadModel extends BaseReadModel {
  const DeviceStatusReadModel({
    required this.autoStart,
    required this.canOpen,
    required this.homeMode,
    required this.canInstall,
    required this.version,
    this.keepScreenOn = true,
    this.tvSleep = Duration.zero,
    this.selfUpdate = true,
    this.tv = true,
    this.canLocate = false,
    this.store = AppStoreEnum.none,
    this.lowRam = false,
    this.screenOffMissing = false,
  });

  static const DeviceStatusReadModel unknown = DeviceStatusReadModel(
    autoStart: true,
    canOpen: true,
    homeMode: false,
    canInstall: true,
    version: CharConstants.empty,
  );

  final bool autoStart;
  final bool canOpen;
  final bool homeMode;
  final bool canInstall;
  final String version;
  final bool keepScreenOn;
  final Duration tvSleep;
  final bool selfUpdate;
  final bool tv;
  final bool canLocate;
  final AppStoreEnum store;
  final bool lowRam;
  final bool screenOffMissing;

  @override
  List<Object?> get props => <Object?>[
    autoStart,
    canOpen,
    homeMode,
    canInstall,
    version,
    keepScreenOn,
    tvSleep,
    selfUpdate,
    tv,
    canLocate,
    store,
    lowRam,
    screenOffMissing,
  ];
}
