import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/weather/enums/weather_sky_enum.dart';

/// The weather at the moment of the download: whole °C, the [sky], and
/// whether it was [night] (a clear night shows a moon).
final class WeatherNowReadModel extends BaseReadModel {
  const WeatherNowReadModel({
    required this.degrees,
    required this.sky,
    required this.night,
  });

  final int degrees;
  final WeatherSkyEnum sky;
  final bool night;

  @override
  List<Object?> get props => <Object?>[degrees, sky, night];
}
