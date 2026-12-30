import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/weather/enums/weather_sky_enum.dart';

/// One day of the forecast: its [sky], the [high] and [low] in whole °C and
/// the chance of [rain] in percent (null: the source gave none).
final class WeatherDayReadModel extends BaseReadModel {
  const WeatherDayReadModel({
    required this.date,
    required this.sky,
    required this.high,
    required this.low,
    this.rain,
  });

  final DateTime date;
  final WeatherSkyEnum sky;
  final int high;
  final int low;
  final int? rain;

  @override
  List<Object?> get props => <Object?>[date, sky, high, low, rain];
}
