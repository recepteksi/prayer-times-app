import 'package:prayer_times_tv/domain/board/enums/sky_phase_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';
import 'package:prayer_times_tv/domain/times/read_models/day_times_read_model.dart';

/// Builds the [ScheduleReadModel] for `now` from `today` and tomorrow's imsak
/// (`tomorrowImsak`, needed after isha).
///
/// "Just entered" lasts [enteredMinutes] (long enough to notice; then the
/// countdown is back) and skips sunrise ([sunrise]); the
/// sky is dawn from imsak until [twilightMinutes] after sunrise, day until
/// that long before maghrib, then dusk, and night after isha.
///
/// In a northern summer isha may fall after midnight (Anchorage: 00:30). Its
/// minutes then run past the day ([minutesPerDay]), and in the first minutes
/// of a day the period is still `yesterday`'s maghrib, with that isha next.
abstract final class ScheduleRules {
  static const int sunrise = 1;
  static const int maghrib = 4;
  static const int isha = 5;
  static const int enteredMinutes = 2;
  static const int twilightMinutes = 40;
  static const int minutesPerHour = 60;
  static const int minutesPerDay = 1440;

  static ScheduleReadModel compute(
    DateTime now,
    DayTimesReadModel today,
    DateTime tomorrowImsak, {
    DayTimesReadModel? yesterday,
  }) {
    final List<int> m = today.minutes;
    final DateTime? late =
        yesterday != null && yesterday.minutes[isha] >= minutesPerDay
        ? yesterday.at(isha)
        : null;
    if (late != null && now.isBefore(late)) {
      return ScheduleReadModel(
        minutes: m,
        currentIndex: maghrib,
        nextIndex: isha,
        next: late,
        nextNameIndex: isha,
        justEnteredIndex: null,
        phase: SkyPhaseEnum.night,
      );
    }
    final bool lateEntered =
        late != null && now.difference(late).inMinutes < enteredMinutes;
    int? current;
    for (int i = 0; i < m.length; i++) {
      if (!now.isBefore(today.at(i))) current = i;
    }
    final int? nextIndex = current == null
        ? 0
        : (current < m.length - 1 ? current + 1 : null);
    final bool entered =
        current != null &&
        current != sunrise &&
        now.difference(today.at(current)).inMinutes < enteredMinutes;
    final int mins = now.hour * minutesPerHour + now.minute;
    final SkyPhaseEnum phase = mins < m[0] || mins >= m[isha]
        ? SkyPhaseEnum.night
        : mins < m[sunrise] + twilightMinutes
        ? SkyPhaseEnum.dawn
        : mins < m[maghrib] - twilightMinutes
        ? SkyPhaseEnum.day
        : SkyPhaseEnum.dusk;
    return ScheduleReadModel(
      minutes: m,
      currentIndex: current,
      nextIndex: nextIndex,
      next: nextIndex != null ? today.at(nextIndex) : tomorrowImsak,
      nextNameIndex: nextIndex ?? 0,
      justEnteredIndex: entered ? current : (lateEntered ? isha : null),
      phase: phase,
    );
  }
}
