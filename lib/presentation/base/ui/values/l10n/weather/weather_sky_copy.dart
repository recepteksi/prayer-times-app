import 'package:prayer_times_tv/domain/weather/enums/weather_sky_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// The sky in words, under its picture.
String weatherSkyCopy(WeatherSkyEnum sky) => switch (sky) {
  WeatherSkyEnum.clear => strings.skyClear,
  WeatherSkyEnum.partly => strings.skyPartly,
  WeatherSkyEnum.cloudy => strings.skyCloudy,
  WeatherSkyEnum.fog => strings.skyFog,
  WeatherSkyEnum.drizzle => strings.skyDrizzle,
  WeatherSkyEnum.rain => strings.skyRain,
  WeatherSkyEnum.snow => strings.skySnow,
  WeatherSkyEnum.storm => strings.skyStorm,
};
