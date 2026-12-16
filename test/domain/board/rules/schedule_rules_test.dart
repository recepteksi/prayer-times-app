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

  test('sunrise is not announced as a prayer time', () {
    expect(at(494).justEnteredIndex, isNull);
  });
}
