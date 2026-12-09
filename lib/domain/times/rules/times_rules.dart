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
/// Turkey, so Istanbul's coordinates serve every place.
abstract final class TimesRules {
  static const Set<int> bundledPlaceIds = <int>{9545};
  static const int refreshAheadDays = 45;
  static const int noticeDays = 7;
  static const int keepOtherPlaces = 2;
  static const int prayerCount = 6;

  static List<int> estimate(
    DateTime day,
    Iterable<int> years,
    List<int>? Function(DateTime day) official,
  ) {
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
      final List<double> now = PrayerCalcRules.istanbul.rawMinutes(day);
      final List<double> then = PrayerCalcRules.istanbul.rawMinutes(reference);
      return <int>[
        for (int i = 0; i < prayerCount; i++)
          (hit[i] + now[i] - then[i]).round(),
      ];
    }
    return PrayerCalcRules.istanbul.minutes(day);
  }

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
