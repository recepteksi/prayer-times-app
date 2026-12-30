import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/application/board/use_cases/read_clock_use_case.dart';
import 'package:prayer_times_tv/application/board/use_cases/read_network_time_use_case.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/rules/board_clock_rules.dart';
import 'package:prayer_times_tv/domain/board/rules/network_time_rules.dart';
import 'package:prayer_times_tv/domain/device/interfaces/device_interface.dart';

/// The board's clock and the one timer of the whole app. [clock] moves every
/// second (only the seconds digits and the countdowns listen); each tick hands
/// the board the second that passed (`HomeCubit.onSecond`).
///
/// Every tick reads the device's clock afresh, and the next tick is armed in
/// `finally`, so a failing step never stops the clock; [sync] (every app
/// lifecycle change) reads it again and restarts the timer. The device clock
/// may be wrong on a cheap TV: [checkNetworkTime] (each new minute and
/// lifecycle change) asks the internet for the time (`NetworkTimeRules`) and
/// adds the difference to every reading. The Quran player may need the next
/// tick sooner ([quranWait], [soon]); [stop] while another app is in front.
/// [read]: the time right now, also while the timer is stopped.
///
/// It is the wall clock of the chosen place, which jumps when the place or its
/// daylight saving changes (`HomeCubit.clockJumped`). What lasts a while is
/// measured on [instantOf] a wall time, or with [elapsed].
@injectable
class ClockPart {
  ClockPart(this._networkTime, this._device, this._wall);

  static const Duration _soon = Duration(milliseconds: 50);
  static const int _msPerSecond = 1000;
  static const int _armSlackMs = 5;
  static const int _sameSecondGap = 2;

  final ReadNetworkTimeUseCase _networkTime;
  final DeviceInterface _device;
  final ReadClockUseCase _wall;
  late final ValueNotifier<DateTime> clock = ValueNotifier<DateTime>(read());
  late Duration _ahead = _wall.offset(_deviceNow());
  late final HomeCubit _home;
  Timer? _timer;
  Duration? quranWait;
  Duration _offset = Duration.zero;
  DateTime _nextTimeAt = DateTime.fromMillisecondsSinceEpoch(
    ValueConstants.zero,
  );

  void attach(HomeCubit home) => _home = home;

  void start() => _arm();

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void sync() {
    stop();
    _tick();
    unawaited(checkNetworkTime());
  }

  void soon() {
    quranWait = _soon;
    _arm();
  }

  Future<void> checkNetworkTime() async {
    final DateTime asked = DateTime.now();
    if (asked.isBefore(_nextTimeAt)) return;
    _nextTimeAt = asked.add(
      _device.isWeb ? NetworkTimeRules.checkGapWeb : NetworkTimeRules.checkGap,
    );
    final Duration? measured = await _networkTime();
    if (_home.isClosed || measured == null) return;
    final Duration next = NetworkTimeRules.settle(_offset, measured);
    if (next == _offset) return;
    _offset = next;
    stop();
    _tick();
  }

  DateTime read() => _wall(_deviceNow());

  DateTime instantOf(DateTime wall) => BoardClockRules.instant(wall, _ahead);

  Duration elapsed(DateTime from, DateTime to) =>
      to.difference(from) - _wall.change(from, to);

  DateTime _deviceNow() => DateTime.now().add(_offset);

  void _arm() {
    _timer?.cancel();
    Duration wait = Duration(
      milliseconds: _msPerSecond - _deviceNow().millisecond + _armSlackMs,
    );
    final Duration? q = quranWait;
    if (q != null && q < wait) wait = q;
    _timer = Timer(wait, _tick);
  }

  void _tick() {
    if (_home.isClosed) return;
    try {
      _step();
    } finally {
      if (!_home.isClosed) _arm();
    }
  }

  void _step() {
    quranWait = _home.quran?.player.tick();
    final DateTime now = read();
    final Duration ahead = _wall.offset(_deviceNow());
    final Duration jump = ahead - _ahead;
    final DateTime prev = clock.value.add(jump);
    _ahead = ahead;
    if (jump == Duration.zero &&
        now.second == prev.second &&
        now.minute == prev.minute &&
        now.difference(prev).inSeconds.abs() < _sameSecondGap) {
      return;
    }
    clock.value = now;
    if (jump != Duration.zero) {
      _home.clockJumped(jump);
      _home.slideshow.clockJumped(jump);
      _home.night.clockJumped(jump);
      unawaited(_home.refreshBoard());
    }
    _home.onSecond(prev, now);
  }

  void dispose() {
    stop();
    clock.dispose();
  }
}
