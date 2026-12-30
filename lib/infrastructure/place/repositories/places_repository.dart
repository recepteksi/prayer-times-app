import 'dart:convert';

import 'package:either_dart/either.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/infrastructure/network/diyanet_client.dart';

/// Diyanet's live place list first; offline, the copy bundled in the APK
/// (assets/data/places.json, fetched 2026-11-23; coordinates from GeoNames,
/// tool/places/add_coordinates.py). It never fails: the bundled list always
/// answers. The rest of the world is bundled only (assets/data/
/// world_places.json, tool/places/build_world.py): Diyanet's list knows
/// neither time zones nor positions. It is read when a menu or "use my
/// location" asks for it.
@LazySingleton(as: PlacesRepositoryInterface)
class PlacesRepository extends BaseRepository
    implements PlacesRepositoryInterface {
  PlacesRepository(this._client);

  final DiyanetClient _client;
  Map<ProvinceEntity, List<PlaceEntity>>? _bundled;
  Map<CountryEntity, Map<ProvinceEntity, List<PlaceEntity>>>? _world;

  Future<Map<CountryEntity, Map<ProvinceEntity, List<PlaceEntity>>>>
  _abroad() async {
    final Map<CountryEntity, Map<ProvinceEntity, List<PlaceEntity>>>? cached =
        _world;
    if (cached != null) return cached;
    final Map<Object?, Object?> json = jsonDecode(
      await rootBundle.loadString('assets/data/world_places.json'),
    ) as Map<Object?, Object?>;
    final List<String> zones = (json['zones']! as List<Object?>).cast<String>();
    return _world = <CountryEntity, Map<ProvinceEntity, List<PlaceEntity>>>{
      for (final Map<Object?, Object?> c in _maps(json['countries']))
        CountryEntity(
          diyanetId: c['id']! as int,
          code: c['code']! as String,
          name: c['tr']! as String,
          nameEn: c['en']! as String,
        ): <ProvinceEntity, List<PlaceEntity>>{
          for (final Map<Object?, Object?> r in _maps(c['regions']))
            ProvinceEntity(
              diyanetId: r['id']! as int,
              name: r['name']! as String,
              country: c['code']! as String,
            ): <PlaceEntity>[
              for (final Object? row in r['places']! as List<Object?>)
                if (row case <Object?>[
                  final int id,
                  final String name,
                  final int zone,
                  ...final List<Object?> at,
                ])
                  PlaceEntity(
                    diyanetId: id,
                    district: name,
                    province: r['name']! as String,
                    latitude: (at.firstOrNull as num?)?.toDouble(),
                    longitude: (at.lastOrNull as num?)?.toDouble(),
                    country: c['code']! as String,
                    zone: zones[zone],
                  ),
            ],
        },
    };
  }

  static Iterable<Map<Object?, Object?>> _maps(Object? list) =>
      (list! as List<Object?>).cast<Map<Object?, Object?>>();

  @override
  Future<List<CountryEntity>> countries() async => <CountryEntity>[
    PlaceRules.turkey,
    ...(await _abroad()).keys,
  ];

  Future<Map<ProvinceEntity, List<PlaceEntity>>> _load() async {
    final Map<ProvinceEntity, List<PlaceEntity>>? cached = _bundled;
    if (cached != null) return cached;
    final Map<Object?, Object?> json = jsonDecode(
      await rootBundle.loadString('assets/data/places.json'),
    ) as Map<Object?, Object?>;
    return _bundled = <ProvinceEntity, List<PlaceEntity>>{
      for (final Object? p in json['provinces']! as List<Object?>)
        if (p case final Map<Object?, Object?> province)
          ProvinceEntity(
            diyanetId: province['id']! as int,
            name: province['name']! as String,
          ): <PlaceEntity>[
            for (final Object? d in province['districts']! as List<Object?>)
              if (d case final Map<Object?, Object?> district)
                PlaceEntity(
                  diyanetId: district['id']! as int,
                  district: district['name']! as String,
                  province: province['name']! as String,
                  latitude: (district['lat'] as num?)?.toDouble(),
                  longitude: (district['lon'] as num?)?.toDouble(),
                ),
          ],
    };
  }

  @override
  Future<List<PlaceEntity>> located() async => <PlaceEntity>[
    for (final List<PlaceEntity> districts in (await _load()).values)
      ...districts.where((PlaceEntity p) => p.latitude != null),
    for (final Map<ProvinceEntity, List<PlaceEntity>> states
        in (await _abroad()).values)
      for (final List<PlaceEntity> places in states.values)
        ...places.where((PlaceEntity p) => p.latitude != null),
  ];

  @override
  Future<Either<Failure, List<ProvinceEntity>>> provinces(
    CountryEntity country,
  ) async => country != PlaceRules.turkey
      ? Right<Failure, List<ProvinceEntity>>(
          (await _abroad())[country]?.keys.toList() ?? const <ProvinceEntity>[],
        )
      : Right<Failure, List<ProvinceEntity>>(
          await guardOr<List<ProvinceEntity>?>(_client.fetchProvinces, null) ??
              (await _load()).keys.toList(),
        );

  @override
  Future<Either<Failure, List<PlaceEntity>>> districts(
    ProvinceEntity province,
  ) async {
    if (province.country.isNotEmpty) {
      return Right<Failure, List<PlaceEntity>>(<PlaceEntity>[
        for (final Map<ProvinceEntity, List<PlaceEntity>> states
            in (await _abroad()).values)
          ...?states[province],
      ]);
    }
    return Right<Failure, List<PlaceEntity>>(
      await guardOr<List<PlaceEntity>?>(
            () => _client.fetchDistricts(province),
            null,
          ) ??
          (await _load())[province] ??
          const <PlaceEntity>[],
    );
  }
}
