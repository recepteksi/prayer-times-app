import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_day_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/weather/weather_icon.dart';

/// One of the next days: weekday, sky, high and low, chance of rain.
class WeatherDayTile extends StatelessWidget {
  const WeatherDayTile(this.day, {super.key});

  final WeatherDayReadModel day;

  @override
  Widget build(BuildContext context) {
    final int? rain = day.rain;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppText(
          DateCopy.weekday(day.date),
          style: const TextStyle(color: AppPalette.ink, fontSize: 25),
        ),
        const SizedBox(height: 10),
        WeatherIcon(day.sky, size: 54),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              '${day.high}°',
              style: const TextStyle(
                color: AppPalette.ink,
                fontSize: 32,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 14),
            AppText(
              '${day.low}°',
              style: const TextStyle(color: AppPalette.muted, fontSize: 32),
            ),
          ],
        ),
        if (rain != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.water_drop_outlined,
                size: 18,
                color: AppPalette.muted,
              ),
              const SizedBox(width: 4),
              AppText(
                strings.weatherRainShort(rain),
                style: const TextStyle(color: AppPalette.muted, fontSize: 21),
              ),
            ],
          ),
      ],
    );
  }
}
