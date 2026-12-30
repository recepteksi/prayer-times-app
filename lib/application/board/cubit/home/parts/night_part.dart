import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/rules/night_rest_rules.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';

/// The TV's rest on the board (`NightRestRules`: night and mid-morning).
/// The board's minute calls [check]; inside a rest window, with the setting on and the remote left
/// alone for `NightRestRules.idle`, [resting] holds the wake time, the
/// screen goes dark and Android may let the TV sleep (`DeviceInterface.rest`),
/// with an alarm that wakes it when the window ends. [used]: a key, a
/// touch, the TV switched on by hand or the app back in front ends a rest at
/// once and puts the next one off for that idle time; back in front it is
/// given the time ([used] `at`), as the board's clock stands still while the TV
/// sleeps ([usedAt]); it moves along when the clock jumps ([clockJumped]). A rest
/// closes the menu and any page over the board. No timer of its own;
/// while resting the board's minute does only this check, the update check
/// and the phone remote's mailbox (a paired phone can still end the rest),
/// and Quran audio is stopped.
@injectable
class NightPart {
  NightPart(this._device);

  final DeviceInterface _device;
  late final HomeCubit _home;
  final ValueNotifier<DateTime?> resting = ValueNotifier<DateTime?>(null);
  DateTime? _usedAt;

  void attach(HomeCubit home) => _home = home;

  DateTime? get usedAt => _usedAt;

  bool get isResting => resting.value != null;

  void check(DateTime now) {
    final BoardSettingsReadModel s = _home.settings;
    final bool on =
        _home.state.board.device.tv && (s.nightRest || s.morningRest);
    final DateTime? wake = on
        ? NightRestRules.wakeAt(
            now,
            _home.state.board.schedule,
            night: s.nightRest,
            morning: s.morningRest,
          )
        : null;
    final bool due = NightRestRules.due(now, wake);
    final bool idle = NightRestRules.leftAlone(now, _usedAt);
    if (due && idle && !isResting) {
      resting.value = wake;
      _home.closeMenu();
      _home.look.toFront.value += ValueConstants.one;
      unawaited(_home.quran?.stop());
      unawaited(_device.rest(_home.ticker.elapsed(now, wake!)));
    } else if (!due && isResting) {
      _end();
    }
  }

  void used({DateTime? at}) {
    _usedAt = at ?? _home.now;
    if (isResting) _end();
  }

  void clockJumped(Duration by) => _usedAt = _usedAt?.add(by);

  void _end() {
    resting.value = null;
    unawaited(_device.awake());
    unawaited(_home.play.onScreen(restart: false));
  }

  void dispose() => resting.dispose();
}
