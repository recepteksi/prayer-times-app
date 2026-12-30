import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/domain/weather/enums/weather_sky_enum.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';
import 'package:prayer_times_tv/infrastructure/config/app_storage.dart';
import 'package:prayer_times_tv/infrastructure/network/open_meteo_client.dart';
import 'package:prayer_times_tv/infrastructure/platform/file_store_interface.dart';
import 'package:prayer_times_tv/infrastructure/weather/repositories/weather_repository.dart';

final class _Files implements FileStoreInterface {
  final Map<String, String> files = <String, String>{};

  @override
  Iterable<String> names() => files.keys;

  @override
  String? read(String name) => files[name];

  @override
  void write(String name, String text) => files[name] = text;

  @override
  void delete(String name) => files.remove(name);

  @override
  DateTime modified(String name) => DateTime(2026);
}

final class _Places implements PlacesRepositoryInterface {
  @override
  Future<List<PlaceEntity>> located() async => const <PlaceEntity>[
    PlaceEntity(
      diyanetId: 9545,
      district: 'PENDİK',
      province: 'İSTANBUL',
      latitude: 40.8775,
      longitude: 29.2517,
    ),
  ];

  @override
  Future<List<CountryEntity>> countries() => throw UnimplementedError();

  @override
  Future<Either<Failure, List<ProvinceEntity>>> provinces(CountryEntity c) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<PlaceEntity>>> districts(ProvinceEntity p) =>
      throw UnimplementedError();
}

/// Open-Meteo's answer of 2026-12-30 for Pendik, cut to two days.
final class _Client implements OpenMeteoClient {
  String answer =
      '{"current":{"time":"2026-12-30T20:30","temperature_2m":6.5,'
      '"weather_code":3,"is_day":0},"daily":{"time":["2026-12-30",'
      '"2026-12-31"],"weather_code":[45,2],"temperature_2m_max":[10.1,12.0],'
      '"temperature_2m_min":[-0.4,4.6],'
      '"precipitation_probability_max":[5,null]}}';
  double? latitude;
  String? zone;

  @override
  Future<String> fetch({
    required double latitude,
    required double longitude,
    required String zone,
  }) async {
    this.latitude = latitude;
    this.zone = zone;
    return answer;
  }
}

void main() {
  final DateTime at = DateTime.utc(2026, 12, 30, 20, 30);
  const PlaceEntity elsewhere = PlaceEntity(
    diyanetId: 1,
    district: 'X',
    province: 'X',
  );

  test('a forecast is read, kept and there again after a restart', () async {
    final _Files files = _Files();
    final _Client client = _Client();
    WeatherRepository open() =>
        WeatherRepository(AppStorage(files: files), _Places(), client);
    final WeatherRepository repo = open();
    expect(repo.read(PlaceRules.home), isNull);
    expect(await repo.download(PlaceRules.home, now: at), isTrue);
    expect(client.latitude, 40.8775, reason: "the bundled list's position");
    final WeatherReadModel w = repo.read(PlaceRules.home)!;
    expect(w.fetchedAt, at);
    expect(w.now!.degrees, 7);
    expect(w.now!.night, isTrue);
    expect(w.days.first.sky, WeatherSkyEnum.fog);
    expect((w.days.first.high, w.days.first.low), (10, 0));
    expect(w.days.last.rain, isNull);
    expect(open().read(PlaceRules.home), w);
    expect(repo.read(elsewhere), isNull, reason: "another place's weather");
  });

  test('a failed download keeps the last forecast', () async {
    final _Client client = _Client();
    final WeatherRepository repo = WeatherRepository(
      AppStorage(files: _Files()),
      _Places(),
      client,
    );
    await repo.download(PlaceRules.home, now: at);
    final WeatherReadModel? w = repo.read(PlaceRules.home);
    client.answer = '{"error":true}';
    expect(await repo.download(PlaceRules.home, now: at), isFalse);
    expect(repo.read(PlaceRules.home), w);
    expect(await repo.download(elsewhere, now: at), isFalse);
  });

  test("a place abroad brings its own position and its days' zone", () async {
    final _Client client = _Client();
    final WeatherRepository repo = WeatherRepository(
      AppStorage(files: _Files()),
      _Places(),
      client,
    );
    await repo.download(PlaceRules.home, now: at);
    expect(client.zone, 'Europe/Istanbul');
    const PlaceEntity berlin = PlaceEntity(
      diyanetId: 11002,
      district: 'Berlin',
      province: 'Berlin',
      country: 'DE',
      zone: 'Europe/Berlin',
      latitude: 52.524,
      longitude: 13.411,
    );
    expect(await repo.download(berlin, now: at), isTrue);
    expect(client.latitude, 52.524);
    expect(client.zone, 'Europe/Berlin');
  });

  test('a broken file is no forecast', () {
    final _Files files = _Files()..files['weather.json'] = '{"place":';
    expect(
      WeatherRepository(
        AppStorage(files: files),
        _Places(),
        _Client(),
      ).read(PlaceRules.home),
      isNull,
    );
  });
}
