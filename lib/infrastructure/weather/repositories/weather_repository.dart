import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';
import 'package:prayer_times_tv/domain/weather/interfaces/weather_repository_interface.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_day_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_now_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';
import 'package:prayer_times_tv/domain/weather/rules/weather_rules.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/network/open_meteo_client.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';

/// The forecast in one small file ([_file]): `{place, at, data}`, `data`
/// being Open-Meteo's own answer. The file is read once ([_opened]), then the
/// forecast stays in memory. The chosen place may come without its position
/// (Diyanet's live list has none): the bundled list gives it.
@LazySingleton(as: WeatherRepositoryInterface)
class WeatherRepository extends BaseRepository
    implements WeatherRepositoryInterface {
  WeatherRepository(AppStorage storage, this._places, this._client)
    : _files = storage.files;

  static const String _file = 'weather.json';
  static const String _turkey = 'Europe/Istanbul';

  final FileStoreInterface? _files;
  final PlacesRepositoryInterface _places;
  final OpenMeteoClient _client;
  bool _opened = false;
  String? _placeId;
  WeatherReadModel? _kept;

  @override
  WeatherReadModel? read(PlaceEntity place) {
    if (!_opened) {
      _opened = true;
      guardSyncOr<void>(_open, null);
    }
    return _placeId == place.id ? _kept : null;
  }

  void _open() {
    final String? text = _files?.read(_file);
    if (text == null) return;
    final Map<Object?, Object?> json =
        jsonDecode(text) as Map<Object?, Object?>;
    _kept = _parse(json['data'], DateTime.parse(json['at']! as String));
    _placeId = json['place']! as String;
  }

  @override
  Future<bool> download(PlaceEntity place, {required DateTime now}) =>
      guardOr(() async {
        final PlaceEntity? town = place.latitude != null
            ? place
            : (await _places.located())
                  .where((PlaceEntity p) => p == place)
                  .firstOrNull;
        final double? latitude = town?.latitude;
        final double? longitude = town?.longitude;
        if (latitude == null || longitude == null) return false;
        final Object? data = jsonDecode(
          await _client.fetch(
            latitude: latitude,
            longitude: longitude,
            zone: place.abroad ? place.zone : _turkey,
          ),
        );
        _kept = _parse(data, now);
        _placeId = place.id;
        _opened = true;
        guardSyncOr<void>(
          () => _files?.write(
            _file,
            jsonEncode(<String, Object?>{
              'place': place.id,
              'at': now.toIso8601String(),
              'data': data,
            }),
          ),
          null,
        );
        return true;
      }, false);

  static WeatherReadModel _parse(Object? data, DateTime at) {
    final Map<Object?, Object?> json = data! as Map<Object?, Object?>;
    final Map<Object?, Object?> daily = json['daily']! as Map<Object?, Object?>;
    final Map<Object?, Object?> now = json['current']! as Map<Object?, Object?>;
    List<Object?> column(String name) => daily[name]! as List<Object?>;
    final List<Object?> skies = column('weather_code');
    final List<Object?> highs = column('temperature_2m_max');
    final List<Object?> lows = column('temperature_2m_min');
    final List<Object?> rains = column('precipitation_probability_max');
    return WeatherReadModel(
      fetchedAt: at,
      days: <WeatherDayReadModel>[
        for (final (int i, Object? date) in column('time').indexed)
          WeatherDayReadModel(
            date: DateTime.parse(date! as String),
            sky: WeatherRules.sky((skies[i]! as num).toInt()),
            high: (highs[i]! as num).round(),
            low: (lows[i]! as num).round(),
            rain: (rains[i] as num?)?.round(),
          ),
      ],
      now: WeatherNowReadModel(
        degrees: (now['temperature_2m']! as num).round(),
        sky: WeatherRules.sky((now['weather_code']! as num).toInt()),
        night: now['is_day'] == ValueConstants.zero,
      ),
    );
  }
}
