import 'package:material_ui/material_ui.dart';
import 'package:prayer_times_tv/domain/weather/enums/weather_sky_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/app_palette.dart';

/// The sky as one calm picture: sun and moon in the accent colour, the rest
/// in ink; partly cloudy is the sun (or the moon at [night]) behind a cloud.
class WeatherIcon extends StatelessWidget {
  const WeatherIcon(
    this.sky, {
    super.key,
    required this.size,
    this.night = false,
  });

  final WeatherSkyEnum sky;
  final double size;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final IconData light = night ? Icons.nightlight_round : Icons.wb_sunny;
    if (sky == WeatherSkyEnum.partly) {
      return SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned(
              right: size * .04,
              top: size * .06,
              child: Icon(light, size: size * .56, color: AppPalette.accent),
            ),
            Positioned(
              left: 0,
              bottom: 0,
              child: Icon(Icons.cloud, size: size * .8, color: AppPalette.ink),
            ),
          ],
        ),
      );
    }
    return Icon(
      switch (sky) {
        WeatherSkyEnum.clear || WeatherSkyEnum.partly => light,
        WeatherSkyEnum.cloudy => Icons.cloud,
        WeatherSkyEnum.fog => Icons.foggy,
        WeatherSkyEnum.drizzle => Icons.grain,
        WeatherSkyEnum.rain => Icons.water_drop,
        WeatherSkyEnum.snow => Icons.ac_unit,
        WeatherSkyEnum.storm => Icons.thunderstorm,
      },
      size: size,
      color: sky == WeatherSkyEnum.clear ? AppPalette.accent : AppPalette.ink,
    );
  }
}
