import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_day_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';
import 'package:prayer_times_tv/presentation/base/ui/widgets/text/app_text.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/board.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/section_label.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/weather/weather_day_tile.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/weather/weather_today.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/wide/reading_footer.dart';

/// The weather slide, built like the verse and hadith screens: today large,
/// the next days in a row under a hairline, the source's name (its licence
/// asks for it) and the slim [ReadingFooter], which names the place. The
/// slideshow skips the slide without a forecast; should it show, it says why.
List<Widget> weatherLayout(Board b) {
  final WeatherReadModel? w = b.weather;
  return [
    Positioned(
      left: 80,
      right: 80,
      top: 44,
      child: SectionLabel(strings.designWeather, size: 22),
    ),
    if (w == null)
      Positioned(
        left: 70,
        right: 70,
        top: 104,
        bottom: 132,
        child: Center(
          child: AppText(
            strings.weatherNone,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppPalette.muted, fontSize: 30),
          ),
        ),
      )
    else ...[
      Positioned(
        left: 60,
        right: 60,
        top: 92,
        height: 210,
        child: WeatherToday(w),
      ),
      Positioned(
        left: 80,
        right: 80,
        top: 322,
        child: Container(
          height: 1,
          color: AppPalette.white.withValues(alpha: .1),
        ),
      ),
      Positioned(
        left: 60,
        right: 60,
        top: 342,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final WeatherDayReadModel d in w.days.skip(1))
              Expanded(child: WeatherDayTile(d)),
          ],
        ),
      ),
      Positioned(
        left: 60,
        right: 60,
        top: 548,
        child: AppText(
          strings.weatherSource,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppPalette.muted, fontSize: 16),
        ),
      ),
    ],
    Positioned(left: 40, right: 40, bottom: 26, child: ReadingFooter(b)),
  ];
}
