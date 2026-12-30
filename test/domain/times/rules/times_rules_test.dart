import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/times/rules/prayer_calc_rules.dart';
import 'package:prayer_times_tv/domain/times/rules/times_rules.dart';

void main() {
  final PrayerCalcRules gyumri = PrayerCalcRules.istanbul.at(40.793, 43.846);
  Duration yerevan(DateTime _) => const Duration(hours: 4);
  List<int> moved(List<int> m, int by) => <int>[for (final int t in m) t + by];

  test("a table on another clock is moved onto the city's own", () {
    for (final int month in <int>[1, 4, 7, 10]) {
      final List<int> own = TimesRules.calculated(
        DateTime.utc(2027, month, 15),
        gyumri,
        yerevan,
      );
      expect(TimesRules.onClock(moved(own, -120), own), own);
      expect(TimesRules.onClock(moved(own, 60), own), own);
      expect(
        TimesRules.onClock(moved(own, 7), own),
        moved(own, 7),
        reason: 'a few minutes are how Diyanet reckons, not another clock',
      );
    }
  });

  test('across the date line noon stays on its own day', () {
    final List<int> apia = TimesRules.calculated(
      DateTime.utc(2027, 1, 15),
      PrayerCalcRules.istanbul.at(-13.833, -171.767),
      (DateTime _) => const Duration(hours: 13),
    );
    expect(apia[2], inInclusiveRange(700, 800));
  });

  test('a table that does not fit the position stays as published', () {
    final DateTime day = DateTime.utc(2027, 1, 15);
    final List<int> own = TimesRules.calculated(day, gyumri, yerevan);
    final List<int> north = moved(
      TimesRules.calculated(
        day,
        PrayerCalcRules.istanbul.at(60, 43.846),
        yerevan,
      ),
      60,
    );
    expect(TimesRules.onClock(north, own), north);
  });

  test('an isha after midnight runs on past the day', () {
    expect(
      TimesRules.ascending(<int>[216, 276, 846, 1130, 1416, 30]).last,
      1470,
    );
    const List<int> usual = <int>[400, 500, 780, 930, 1070, 1160];
    expect(TimesRules.ascending(usual), usual);
  });

  test('an estimate follows the day the clocks change this year', () {
    Duration berlin(DateTime d) => Duration(
      hours: d.isBefore(DateTime.utc(d.year, 3, d.year == 2027 ? 28 : 26))
          ? 1
          : 2,
    );
    final PrayerCalcRules calc = PrayerCalcRules.istanbul.at(52.52, 13.41);
    List<int> table(DateTime d) => TimesRules.calculated(d, calc, berlin);
    final DateTime day = DateTime.utc(2028, 3, 27);
    final List<int> estimate = TimesRules.estimate(
      day,
      <int>[2027],
      table,
      calc: calc,
      offset: berlin,
    );
    for (final (int i, int m) in table(day).indexed) {
      expect(estimate[i], closeTo(m, 1));
    }
  });
}
