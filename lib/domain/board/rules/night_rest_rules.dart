import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';

/// When a TV rests (owner 2026-12-19: less heat, yet it must come back by
/// itself): at night from [afterIsha] past the night prayer until
/// [beforeImsak] before the dawn prayer (`night`), and in the morning from
/// [afterSunrise] past sunrise until [beforeDhuhr] before the noon prayer
/// (`morning`; owner 2026-12-20, a setting of its own). A window shorter than [shortest] is no rest. A key
/// or a touch puts the rest off until the remote has been left alone for
/// [idle] (owner: a button press delays the sleep).
///
/// [wakeAt] is the time the board comes back when `now` is inside the rest,
/// null when the board should be awake. After midnight the rest began after
/// yesterday's isha; today's isha stands in for it (they differ by a minute).
/// Midnight is taken from `now` itself, so a board clock kept in UTC form
/// (Turkey's wall time) is never mixed with the device's local time.
/// [due]: a rest is worth starting, its wake more than a minute away (a wake
/// this close is left to run out). [leftAlone]: nobody used the board for
/// [idle]; a last use in the future (the TV's clock was set back) counts by its
/// distance too, so it cannot keep the TV awake for days.
abstract final class NightRestRules {
  static const Duration afterIsha = Duration(hours: 1);
  static const Duration beforeImsak = Duration(minutes: 30);
  static const Duration afterSunrise = Duration(hours: 1);
  static const Duration beforeDhuhr = Duration(hours: 1);
  static const Duration shortest = Duration(hours: 1);
  static const Duration idle = Duration(minutes: 10);
  static const Duration _day = Duration(days: 1);

  static DateTime? wakeAt(
    DateTime now,
    ScheduleReadModel s, {
    bool night = true,
    bool morning = false,
  }) {
    final DateTime day = now.subtract(
      Duration(
        hours: now.hour,
        minutes: now.minute,
        seconds: now.second,
        milliseconds: now.millisecond,
        microseconds: now.microsecond,
      ),
    );
    final DateTime imsak = day.add(Duration(minutes: s.minutes.first));
    final DateTime isha = day.add(Duration(minutes: s.minutes.last));
    final DateTime dawn = imsak.subtract(beforeImsak);
    final DateTime? forenoon = morning ? _forenoonWake(now, day, s) : null;
    if (forenoon != null || !night) return forenoon;
    if (now.isBefore(dawn)) {
      final DateTime start = isha.subtract(_day).add(afterIsha);
      final bool resting =
          !now.isBefore(start) && dawn.difference(start) >= shortest;
      return resting ? dawn : null;
    }
    final DateTime start = isha.add(afterIsha);
    if (now.isBefore(start)) return null;
    final DateTime next = s.nextIndex == null ? s.next : imsak.add(_day);
    final DateTime wake = next.subtract(beforeImsak);
    return wake.difference(start) >= shortest && now.isBefore(wake)
        ? wake
        : null;
  }

  static DateTime? _forenoonWake(
    DateTime now,
    DateTime day,
    ScheduleReadModel s,
  ) {
    final DateTime start = day
        .add(Duration(minutes: s.minutes[ValueConstants.one]))
        .add(afterSunrise);
    final DateTime wake = day
        .add(Duration(minutes: s.minutes[ValueConstants.two]))
        .subtract(beforeDhuhr);
    final bool inside = !now.isBefore(start) && now.isBefore(wake);
    return inside && wake.difference(start) >= shortest ? wake : null;
  }

  static bool leftAlone(DateTime now, DateTime? usedAt) =>
      usedAt == null || now.difference(usedAt).abs() >= idle;

  static bool due(DateTime now, DateTime? wake) =>
      wake != null &&
      wake.difference(now) > const Duration(minutes: ValueConstants.one);
}
