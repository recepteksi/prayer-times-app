import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';
import 'package:prayer_times_tv/domain/board/rules/schedule_rules.dart';
import 'package:prayer_times_tv/domain/times/enums/times_source_enum.dart';
import 'package:prayer_times_tv/domain/times/read_models/day_times_read_model.dart';

void main() {
  final DateTime day = DateTime.utc(2026, 12, 16);
  final DayTimesReadModel today = DayTimesReadModel(
    date: day,
    minutes: const <int>[402, 494, 783, 922, 1063, 1150],
    source: TimesSourceEnum.values.first,
  );
  ScheduleReadModel at(int minute, [int second = 0]) => ScheduleRules.compute(
    day.add(Duration(minutes: minute, seconds: second)),
    today,
    day.add(const Duration(days: 1, minutes: 402)),
  );

  // A user's photo (2026-12-16): nine minutes after isha the board still said
  // "vakti girdi" and gave no countdown.
  test('"vakti girdi" stays two minutes, then the countdown is back', () {
    expect(at(1150).justEnteredIndex, 5);
    expect(at(1151, 59).justEnteredIndex, 5);
    expect(at(1152).justEnteredIndex, isNull);
    expect(at(1159).justEnteredIndex, isNull);
  });

  // Anchorage, 21 June 2027: isha at 00:30, imsak at 03:36.
  test('after midnight the isha of the evening before is still to come', () {
    DayTimesReadModel june(int d) => DayTimesReadModel(
      date: DateTime.utc(2027, 6, d),
      minutes: const <int>[216, 276, 846, 1130, 1416, 1470],
      source: TimesSourceEnum.values.first,
    );
    ScheduleReadModel at(int d, int minute) => ScheduleRules.compute(
      DateTime.utc(2027, 6, d).add(Duration(minutes: minute)),
      june(d),
      june(d + 1).at(0),
      yesterday: june(d - 1),
    );
    final DateTime isha = DateTime.utc(2027, 6, 22, 0, 30);
    expect(at(21, 1430).nextIndex, 5);
    expect(at(21, 1430).next, isha);
    expect(at(22, 10).currentIndex, 4);
    expect(at(22, 10).nextIndex, 5);
    expect(at(22, 10).next, isha);
    expect(at(22, 30).justEnteredIndex, 5);
    expect(at(22, 40).nextIndex, 0);
    expect(at(22, 40).next, june(22).at(0));
  });

  test('sunrise is not announced as a prayer time', () {
    expect(at(494).justEnteredIndex, isNull);
  });
}
