import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/weather/interfaces/weather_repository_interface.dart';
import 'package:prayer_times_tv/domain/weather/rules/weather_rules.dart';

/// Downloads the forecast of a place; [due] says whether the one on the
/// device is missing or old enough to be replaced. True when a new one came.
@injectable
final class SyncWeatherUseCase {
  const SyncWeatherUseCase(this._weather);

  final WeatherRepositoryInterface _weather;

  bool due(PlaceEntity place, DateTime now) =>
      WeatherRules.due(_weather.read(place), now);

  Future<bool> call(PlaceEntity place, {required DateTime now}) =>
      _weather.download(place, now: now);
}
