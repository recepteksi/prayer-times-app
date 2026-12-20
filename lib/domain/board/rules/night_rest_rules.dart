import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';

/// When a TV rests (owner 2026-12-19: less heat, yet it must come back by
/// itself): at night from [afterIsha] past the night prayer until
/// [beforeImsak] before the dawn prayer, and in the morning from
/// [afterSunrise] past sunrise until [beforeDhuhr] before the noon prayer
/// (owner 2026-12-20). A window shorter than [shortest] is no rest. A key
/// or a touch puts the rest off until the remote has been left alone for
/// [idle] (owner: a button press delays the sleep).
///
/// [wakeAt] is the time the board comes back when `now` is inside the rest,
/// null when the board should be awake. After midnight the rest began after
/// yesterday's isha; today's isha stands in for it (they differ by a minute).
/// Midnight is taken from `now` itself, so a board clock kept in UTC form
/// (Turkey's wall time) is never mixed with the device's local time.
/// [due]: a rest is worth starting, its wake more than a minute away (a wake
/// this close is left to run out).
abstract final class NightRestRules {
  static const Duration afterIsha = Duration(hours: 1);
  static const Duration beforeImsak = Duration(minutes: 30);
  static const Duration afterSunrise = Duration(hours: 1);
  static const Duration beforeDhuhr = Duration(hours: 1);
  static const Duration shortest = Duration(hours: 1);
  static const Duration idle = Duration(minutes: 10);
  static const Duration _day = Duration(days: 1);

  static DateTime? wakeAt(DateTime now, ScheduleReadModel s) {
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
    final DateTime morning = imsak.subtract(beforeImsak);
    final DateTime? forenoon = _forenoonWake(now, day, s);
    if (forenoon != null) return forenoon;
    if (now.isBefore(morning)) {
      final DateTime start = isha.subtract(_day).add(afterIsha);
      final bool resting =
          !now.isBefore(start) && morning.difference(start) >= shortest;
      return resting ? morning : null;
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

  static bool due(DateTime now, DateTime? wake) =>
      wake != null &&
      wake.difference(now) > const Duration(minutes: ValueConstants.one);
}
