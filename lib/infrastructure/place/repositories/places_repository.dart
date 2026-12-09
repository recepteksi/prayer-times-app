import 'dart:convert';

import 'package:either_dart/either.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_repository.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';
import 'package:prayer_times_tv/infrastructure/network/diyanet_client.dart';

/// Diyanet's live place list first; offline, the copy bundled in the APK
/// (assets/data/places.json, fetched 2026-11-23; coordinates from GeoNames,
/// tool/places/add_coordinates.py). It never fails: the bundled list always
/// answers.
@LazySingleton(as: PlacesRepositoryInterface)
class PlacesRepository extends BaseRepository
    implements PlacesRepositoryInterface {
  PlacesRepository(this._client);

  final DiyanetClient _client;
  Map<ProvinceEntity, List<PlaceEntity>>? _bundled;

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
  ];

  @override
  Future<Either<Failure, List<ProvinceEntity>>> provinces() async =>
      Right<Failure, List<ProvinceEntity>>(
        await guardOr<List<ProvinceEntity>?>(_client.fetchProvinces, null) ??
            (await _load()).keys.toList(),
      );

  @override
  Future<Either<Failure, List<PlaceEntity>>> districts(
    ProvinceEntity province,
  ) async => Right<Failure, List<PlaceEntity>>(
    await guardOr<List<PlaceEntity>?>(
          () => _client.fetchDistricts(province),
          null,
        ) ??
        (await _load())[province] ??
        const <PlaceEntity>[],
  );
}
