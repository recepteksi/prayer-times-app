import 'package:prayer_times_tv/domain/weather/enums/weather_sky_enum.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_day_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';

/// When a forecast is fetched and how long it may be shown.
///
/// [due]: none yet, or older than [refreshEvery]. [at]: what may be shown at
/// `now`: nothing once it is older than [keepFor] (an old forecast is worse
/// than none, so the slide is skipped), no "now" once that is older than
/// [nowFor], and the days from today on, at most [maxDays]; days that passed
/// are dropped, so today is always first. Ages count both ways: a TV's clock
/// may jump back when it is corrected. [sky] reads the WMO weather codes.
abstract final class WeatherRules {
  static const Duration refreshEvery = Duration(hours: 1);
  static const Duration keepFor = Duration(hours: 24);
  static const Duration nowFor = Duration(hours: 3);
  static const int maxDays = 6;

  static bool due(WeatherReadModel? kept, DateTime now) =>
      kept == null || _age(kept, now) >= refreshEvery;

  static WeatherReadModel? at(WeatherReadModel? kept, DateTime now) {
    if (kept == null || _age(kept, now) >= keepFor) return null;
    final int today = _day(now);
    final List<WeatherDayReadModel> days = kept.days
        .where((WeatherDayReadModel d) => _day(d.date) >= today)
        .take(maxDays)
        .toList();
    if (days.isEmpty || _day(days.first.date) != today) return null;
    return WeatherReadModel(
      fetchedAt: kept.fetchedAt,
      days: days,
      now: _age(kept, now) < nowFor ? kept.now : null,
    );
  }

  static WeatherSkyEnum sky(int code) => switch (code) {
    0 || 1 => WeatherSkyEnum.clear,
    2 => WeatherSkyEnum.partly,
    45 || 48 => WeatherSkyEnum.fog,
    >= 51 && <= 57 => WeatherSkyEnum.drizzle,
    >= 61 && <= 67 || >= 80 && <= 82 => WeatherSkyEnum.rain,
    >= 71 && <= 77 || 85 || 86 => WeatherSkyEnum.snow,
    >= 95 && <= 99 => WeatherSkyEnum.storm,
    _ => WeatherSkyEnum.cloudy,
  };

  static Duration _age(WeatherReadModel w, DateTime now) =>
      now.difference(w.fetchedAt).abs();

  static int _day(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch;
}
