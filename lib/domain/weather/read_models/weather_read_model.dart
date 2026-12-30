import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_day_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_now_read_model.dart';

/// A place's forecast: [days] in order, the weather [now] (null once it is
/// too old to be called that) and when it was downloaded ([fetchedAt], in the
/// board's time).
final class WeatherReadModel extends BaseReadModel {
  const WeatherReadModel({
    required this.fetchedAt,
    required this.days,
    this.now,
  });

  final DateTime fetchedAt;
  final List<WeatherDayReadModel> days;
  final WeatherNowReadModel? now;

  @override
  List<Object?> get props => <Object?>[fetchedAt, days, now];
}
