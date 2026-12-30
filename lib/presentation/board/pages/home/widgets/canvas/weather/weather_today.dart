import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_day_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_now_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/weather/weather_sky_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/weather/weather_icon.dart';

/// Today, large: the sky, the temperature now, and beside it the sky in
/// words, the day's high and low and the chance of rain. When the reading is
/// too old for "now", the day's high stands there and the day's sky.
class WeatherToday extends StatelessWidget {
  const WeatherToday(this.weather, {super.key});

  final WeatherReadModel weather;

  @override
  Widget build(BuildContext context) {
    final WeatherDayReadModel day = weather.days.first;
    final WeatherNowReadModel? now = weather.now;
    final int? rain = day.rain;
    const TextStyle line = TextStyle(color: AppPalette.muted, fontSize: 27);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        WeatherIcon(now?.sky ?? day.sky, size: 160, night: now?.night ?? false),
        const SizedBox(width: 36),
        AppText(
          '${now?.degrees ?? day.high}°',
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: 150,
            height: 1,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(width: 48),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              strings.weatherToday,
              style: TextStyle(
                color: AppPalette.accent,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            AppText(
              weatherSkyCopy(now?.sky ?? day.sky),
              style: const TextStyle(color: AppPalette.ink, fontSize: 42),
            ),
            const SizedBox(height: 8),
            AppText(
              '${strings.weatherHigh(day.high)}  ·  ${strings.weatherLow(day.low)}',
              style: line,
            ),
            if (rain != null) AppText(strings.weatherRain(rain), style: line),
          ],
        ),
      ],
    );
  }
}
