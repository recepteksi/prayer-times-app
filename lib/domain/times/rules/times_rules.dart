import 'package:prayer_times_tv/domain/times/rules/prayer_calc_rules.dart';

/// The times feature's numbers and its one derivation.
///
/// [bundledPlaceIds] ship their table in the APK; [refreshAheadDays]: a
/// download is due when official data ends within that many days;
/// [noticeDays]: the board asks for Wi-Fi when this few official days remain;
/// [keepOtherPlaces]: downloaded tables of other places kept for switching
/// back offline.
///
/// [estimate] gives the times for a day without official data: the official
/// times of the same calendar day in the nearest year on the device
/// (`official` answers a day key or null), shifted by the astronomical change
/// between the two dates — which keeps Diyanet's own seasonal adjustments a
/// plain formula misses. With no official year at all it is the pure
/// calculation. The year-to-year change is practically the same anywhere in
/// Turkey, so Istanbul's coordinates serve every Turkish place; abroad `calc`
/// is the city's own and `offset` its clock on a day: the clocks change on
/// another date every year. [calculated]: the pure calculation
/// (west of the date line, on the east's date, noon is still that day's). [ascending]: Diyanet writes an isha after
/// midnight as "00:30"; its minutes run on past the day instead.
/// [onClock]: a few of Diyanet's tables abroad are written on another clock
/// than the city's (Gyumri two hours, Alamos one). A day whose length fits
/// the city (within [_fits] of `expected`, the city's own calculation), so
/// that its position is surely right, but whose noon is whole hours away is
/// moved onto the city's clock; any other day stays as published.
abstract final class TimesRules {
  static const Set<int> bundledPlaceIds = <int>{9545};
  static const int refreshAheadDays = 45;
  static const int noticeDays = 7;
  static const int keepOtherPlaces = 2;
  static const int prayerCount = 6;
  static const int _minutesPerHour = 60;
  static const int _minutesPerDay = 1440;
  static const int _fits = 15;
  static const int _sunrise = 1;
  static const int _noon = 2;
  static const int _sunset = 4;

  static List<int> estimate(
    DateTime day,
    Iterable<int> years,
    List<int>? Function(DateTime day) official, {
    PrayerCalcRules calc = PrayerCalcRules.istanbul,
    Duration Function(DateTime day)? offset,
  }) {
    int clock(DateTime d) => offset?.call(d).inMinutes ?? 0;

    final List<int> nearest = years.toList()
      ..sort(
        (int a, int b) => (a - day.year).abs().compareTo((b - day.year).abs()),
      );
    for (final int year in nearest) {
      DateTime reference = DateTime.utc(year, day.month, day.day);
      if (reference.month != day.month) {
        reference = DateTime.utc(year, day.month, 28);
      }
      final List<int>? hit = official(reference);
      if (hit == null) continue;
      final List<double> now = calc.rawMinutes(day);
      final List<double> then = calc.rawMinutes(reference);
      final int jump = clock(day) - clock(reference);
      return <int>[
        for (int i = 0; i < prayerCount; i++)
          (hit[i] + now[i] - then[i]).round() + jump,
      ];
    }
    return calculated(day, calc, offset);
  }

  static List<int> calculated(
    DateTime day,
    PrayerCalcRules calc, [
    Duration Function(DateTime day)? offset,
  ]) {
    final int ahead = offset == null
        ? 0
        : offset(day).inMinutes -
              (calc.utcOffsetHours * _minutesPerHour).round();
    final List<int> minutes = calc.minutes(day);
    final int days = ((minutes[_noon] + ahead) / _minutesPerDay).floor();
    return <int>[
      for (final int m in minutes) m + ahead - days * _minutesPerDay,
    ];
  }

  static List<int> onClock(List<int> table, List<int> expected) {
    int length(List<int> m) => m[_sunset] - m[_sunrise];
    final int away = table[_noon] - expected[_noon];
    final int hours = (away / _minutesPerHour).round() * _minutesPerHour;
    final bool sure =
        (length(table) - length(expected)).abs() <= _fits &&
        (away - hours).abs() <= _fits;
    return hours == 0 || !sure || table.first < hours
        ? table
        : <int>[for (final int m in table) m - hours];
  }

  static List<int> ascending(List<int> minutes) => <int>[
    ...minutes.take(prayerCount - 1),
    minutes.last < minutes[prayerCount - 2]
        ? minutes.last + _minutesPerDay
        : minutes.last,
  ];

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
