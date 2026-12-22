import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/board/enums/sky_phase_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';
import 'package:prayer_times_tv/domain/board/rules/night_rest_rules.dart';

void main() {
  // Imsak 06:44, isha 19:11 (Pendik, December).
  const List<int> minutes = <int>[404, 496, 785, 924, 1064, 1151];
  final DateTime day = DateTime(2026, 12, 19);
  DateTime at(int h, int m, {int days = 0}) =>
      day.add(Duration(days: days, hours: h, minutes: m));

  ScheduleReadModel schedule({int? nextIndex = 0, DateTime? next}) =>
      ScheduleReadModel(
        minutes: minutes,
        currentIndex: null,
        nextIndex: nextIndex,
        next: next ?? at(6, 44),
        nextNameIndex: 0,
        justEnteredIndex: null,
        phase: SkyPhaseEnum.values.first,
      );

  test('awake in the day and in the hour after isha', () {
    expect(NightRestRules.wakeAt(at(15, 0), schedule(nextIndex: 3)), isNull);
    expect(
      NightRestRules.wakeAt(at(20, 10), schedule(nextIndex: null)),
      isNull,
    );
  });

  test('rests from isha + 1 h until 30 min before tomorrow\'s imsak', () {
    final DateTime tomorrowImsak = at(6, 45, days: 1);
    final ScheduleReadModel evening = schedule(
      nextIndex: null,
      next: tomorrowImsak,
    );
    expect(NightRestRules.wakeAt(at(20, 11), evening), at(6, 15, days: 1));
    expect(NightRestRules.wakeAt(at(23, 59), evening), at(6, 15, days: 1));
  });

  test('after midnight it rests until 30 min before today\'s imsak', () {
    expect(NightRestRules.wakeAt(at(0, 5), schedule()), at(6, 14));
    expect(NightRestRules.wakeAt(at(6, 13), schedule()), at(6, 14));
    expect(NightRestRules.wakeAt(at(6, 14), schedule()), isNull);
    expect(NightRestRules.wakeAt(at(6, 30), schedule()), isNull);
  });

  test('rests from sunrise + 1 h until 1 h before dhuhr', () {
    // Sunrise 08:16, dhuhr 13:05.
    DateTime? wake(DateTime now, {bool night = true}) => NightRestRules.wakeAt(
      now,
      schedule(nextIndex: 2),
      night: night,
      morning: true,
    );
    expect(wake(at(9, 16)), at(12, 5));
    expect(wake(at(12, 4), night: false), at(12, 5));
    expect(wake(at(9, 15)), isNull);
    expect(wake(at(12, 5)), isNull);
    expect(
      NightRestRules.wakeAt(at(10, 0), schedule(nextIndex: 2)),
      isNull,
      reason: 'the night rest alone keeps the morning awake',
    );
  });

  test('the morning rest alone keeps the night awake', () {
    expect(
      NightRestRules.wakeAt(at(0, 5), schedule(), night: false, morning: true),
      isNull,
    );
  });

  test('no morning rest when sunrise and dhuhr are under 3 h apart', () {
    const List<int> close = <int>[404, 600, 770, 924, 1064, 1151];
    final ScheduleReadModel s = ScheduleReadModel(
      minutes: close,
      currentIndex: 1,
      nextIndex: 2,
      next: at(12, 50),
      nextNameIndex: 2,
      justEnteredIndex: null,
      phase: SkyPhaseEnum.values.first,
    );
    expect(NightRestRules.wakeAt(at(11, 20), s, morning: true), isNull);
  });

  test('a rest that ends within a minute is not started', () {
    expect(NightRestRules.due(at(6, 13, days: 0), at(6, 14)), isFalse);
    expect(NightRestRules.due(at(6, 10), at(6, 14)), isTrue);
    expect(NightRestRules.due(at(6, 10), null), isFalse);
  });

  test('left alone for ten minutes, also after the clock was set back', () {
    expect(NightRestRules.leftAlone(at(2, 0), null), isTrue);
    expect(NightRestRules.leftAlone(at(2, 9), at(2, 0)), isFalse);
    expect(NightRestRules.leftAlone(at(2, 10), at(2, 0)), isTrue);
    expect(NightRestRules.leftAlone(at(2, 0), at(2, 0, days: 1)), isTrue);
  });

  test('a board clock in UTC form wakes at its own wall time', () {
    final DateTime utcDay = DateTime.utc(2026, 12, 20);
    final ScheduleReadModel s = ScheduleReadModel(
      minutes: minutes,
      currentIndex: null,
      nextIndex: 0,
      next: utcDay.add(const Duration(hours: 6, minutes: 44)),
      nextNameIndex: 0,
      justEnteredIndex: null,
      phase: SkyPhaseEnum.values.first,
    );
    final DateTime now = utcDay.add(const Duration(hours: 2));
    final DateTime? wake = NightRestRules.wakeAt(now, s);
    expect(wake, utcDay.add(const Duration(hours: 6, minutes: 14)));
    expect(
      wake!.difference(now),
      const Duration(hours: 4, minutes: 14),
      reason: 'the alarm is set this far ahead (was 1 h 14 min: local vs UTC)',
    );
  });

  test('no rest on a night shorter than an hour', () {
    const List<int> summer = <int>[60, 200, 785, 924, 1300, 1390];
    final ScheduleReadModel s = ScheduleReadModel(
      minutes: summer,
      currentIndex: null,
      nextIndex: 0,
      next: at(1, 0),
      nextNameIndex: 0,
      justEnteredIndex: null,
      phase: SkyPhaseEnum.values.first,
    );
    expect(NightRestRules.wakeAt(at(0, 20), s), isNull);
  });
}
