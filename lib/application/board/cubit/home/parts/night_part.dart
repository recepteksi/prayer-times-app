import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/domain/board/rules/night_rest_rules.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';

/// The TV's night rest on the board (`NightRestRules`). The board's minute
/// calls [check]; inside the night, with the setting on, [resting] holds the
/// wake time, the screen goes dark and Android may let the TV sleep
/// (`DeviceInterface.rest`), with an alarm that wakes it before the dawn
/// prayer. [wake]: a key, the TV switched on by hand, or the app back in
/// front ends the rest at once, and the board stays awake for the rest of
/// that night. [holdTonight]: the setting was just turned on, so tonight the
/// board stays awake (it would go dark under the menu); the rest begins the
/// next night. No timer of its own; while resting the board's minute does
/// only this check, the update check and the phone remote's mailbox (a
/// paired phone can still end the rest), and Quran audio is stopped.
@injectable
class NightPart {
  NightPart(this._device);

  final DeviceInterface _device;
  late final HomeCubit _home;
  final ValueNotifier<DateTime?> resting = ValueNotifier<DateTime?>(null);
  DateTime? _awakeFor;

  void attach(HomeCubit home) => _home = home;

  bool get isResting => resting.value != null;

  void check(DateTime now) {
    final bool on = _home.state.board.device.tv && _home.settings.nightRest;
    final DateTime? wake = on
        ? NightRestRules.wakeAt(now, _home.state.board.schedule)
        : null;
    if (wake != null && wake == _awakeFor) return;
    _awakeFor = null;
    final bool due = NightRestRules.due(now, wake);
    if (due && !isResting) {
      resting.value = wake;
      unawaited(_home.quran?.stop());
      unawaited(_device.rest(wake!.difference(now)));
    } else if (!due && isResting) {
      _end();
    }
  }

  void holdTonight(DateTime now) {
    _awakeFor = NightRestRules.wakeAt(now, _home.state.board.schedule);
  }

  void wake() {
    if (!isResting) return;
    _awakeFor = resting.value;
    _end();
  }

  void _end() {
    resting.value = null;
    unawaited(_device.awake());
    unawaited(_home.play.onScreen(restart: false));
  }

  void dispose() => resting.dispose();
}
