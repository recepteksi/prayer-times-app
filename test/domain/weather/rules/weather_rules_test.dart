import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/weather/enums/weather_sky_enum.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_day_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_now_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';
import 'package:prayer_times_tv/domain/weather/rules/weather_rules.dart';

void main() {
  final DateTime at = DateTime.utc(2026, 12, 30, 20);
  final WeatherReadModel kept = WeatherReadModel(
    fetchedAt: at,
    now: const WeatherNowReadModel(
      degrees: 6,
      sky: WeatherSkyEnum.clear,
      night: true,
    ),
    days: <WeatherDayReadModel>[
      for (int i = 0; i < 7; i++)
        WeatherDayReadModel(
          date: DateTime(2026, 12, 30 + i),
          sky: WeatherSkyEnum.rain,
          high: 10 + i,
          low: i,
        ),
    ],
  );
  WeatherReadModel? after(Duration d) => WeatherRules.at(kept, at.add(d));

  test('a forecast is fetched when missing and once an hour', () {
    expect(WeatherRules.due(null, at), isTrue);
    expect(
      WeatherRules.due(kept, at.add(const Duration(minutes: 59))),
      isFalse,
    );
    expect(WeatherRules.due(kept, at.add(const Duration(hours: 1))), isTrue);
    expect(
      WeatherRules.due(kept, at.subtract(const Duration(days: 3))),
      isTrue,
      reason: 'the clock was corrected backwards',
    );
  });

  test('today is always first, also after midnight', () {
    expect(after(Duration.zero)!.days.first.high, 10);
    expect(after(Duration.zero)!.days, hasLength(WeatherRules.maxDays));
    final WeatherReadModel next = after(const Duration(hours: 5))!;
    expect(next.days.first.high, 11, reason: '31 December');
    expect(next.days, hasLength(WeatherRules.maxDays));
  });

  test('an old reading is not "now", an old forecast is not shown', () {
    expect(after(const Duration(hours: 2))!.now, isNotNull);
    expect(after(const Duration(hours: 3))!.now, isNull);
    expect(after(const Duration(hours: 24)), isNull);
    expect(WeatherRules.at(null, at), isNull);
    expect(WeatherRules.at(kept, at.subtract(const Duration(days: 1))), isNull);
  });

  test('WMO weather codes', () {
    const Map<int, WeatherSkyEnum> codes = <int, WeatherSkyEnum>{
      0: WeatherSkyEnum.clear,
      2: WeatherSkyEnum.partly,
      3: WeatherSkyEnum.cloudy,
      45: WeatherSkyEnum.fog,
      53: WeatherSkyEnum.drizzle,
      65: WeatherSkyEnum.rain,
      75: WeatherSkyEnum.snow,
      81: WeatherSkyEnum.rain,
      86: WeatherSkyEnum.snow,
      95: WeatherSkyEnum.storm,
    };
    codes.forEach(
      (int code, WeatherSkyEnum sky) =>
          expect(WeatherRules.sky(code), sky, reason: '$code'),
    );
  });
}
