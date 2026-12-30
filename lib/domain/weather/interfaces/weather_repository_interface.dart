import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';

/// The forecast of one place, kept on the device. [read] gives the last one
/// downloaded for `place`, however old (null: none, or it was another
/// place's); it is cheap, the board asks every minute. [download] fetches and
/// keeps a new one; false when that fails, and the old one stays.
abstract interface class WeatherRepositoryInterface {
  WeatherReadModel? read(PlaceEntity place);

  Future<bool> download(PlaceEntity place, {required DateTime now});
}
