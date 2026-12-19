import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/application/device/use_cases/read_device_status_use_case.dart';
import 'package:prayer_times_tv/application/device/use_cases/run_device_action_use_case.dart';
import 'package:prayer_times_tv/application/device/use_cases/send_device_texts_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/save_settings_use_case.dart';
import 'package:prayer_times_tv/domain/device/enums/device_action_enum.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';

/// The device under the board. [refresh] reads its status (at start, in
/// front again, with the menu); a device that can locate itself (not the
/// browser) asks once by itself (`locationAsked`), and an update waiting for
/// the install permission is tried again once it is granted. [action]: a
/// menu row for the device (full screen, auto start, home mode…). [sendTexts]:
/// the Android side's texts in the board's language. [link]: a TV's pairing
/// link that opened the app (checked at start and when it comes to the
/// front); the page opens the phone's TV list with it and sets it back.
@injectable
class DevicePart {
  DevicePart(this._read, this._run, this._sendTexts, this._save, this._device);

  static const Duration _fullScreenSettle = Duration(milliseconds: 600);

  final ReadDeviceStatusUseCase _read;
  final RunDeviceActionUseCase _run;
  final SendDeviceTextsUseCase _sendTexts;
  final SaveSettingsUseCase _save;
  final DeviceInterface _device;
  late final HomeCubit _home;
  final ValueNotifier<String?> link = ValueNotifier<String?>(null);

  void attach(HomeCubit home) => _home = home;

  bool get usesPointer => _device.usesPointer;

  bool get isWeb => _device.isWeb;

  bool get fullScreen => _device.fullScreen;

  void sendTexts(Map<String, String> texts) => _sendTexts(texts);

  Future<void> refresh() async {
    final Future<String?> opened = _device.takeLink();
    final DeviceStatusReadModel device = await _read();
    if (_home.isClosed) return;
    _home.show(
      _home.state.withBoard(_home.state.board.copyWith(device: device)),
    );
    if (!isWeb && device.canLocate && !_home.settings.locationAsked) {
      _save(_home.settings.copyWith(locationAsked: true));
      unawaited(_home.times.locatePlace());
    }
    final String? taken = await opened;
    if (taken != null && !_home.isClosed) link.value = taken;
    if (_home.state.status.updateNeedsPermission &&
        device.canInstall &&
        !_home.state.status.checkingUpdate) {
      await _home.updates.checkNow();
    }
  }

  Future<void> action(DeviceActionEnum action) async {
    final DeviceStatusReadModel device = await _run(action);
    if (_home.isClosed) return;
    _home.show(
      _home.state.withBoard(_home.state.board.copyWith(device: device)),
    );
    if (action == DeviceActionEnum.toggleFullScreen) {
      Future<void>.delayed(
        _fullScreenSettle,
        () => _home.emitStatus(
          _home.state.status.copyWith(fullScreen: _device.fullScreen),
        ),
      );
    }
  }
}
