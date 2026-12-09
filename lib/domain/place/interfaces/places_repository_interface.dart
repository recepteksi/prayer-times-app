import 'package:either_dart/either.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';

/// Provinces and districts for the location menu: Diyanet's live list first,
/// the copy bundled in the APK when offline. [located] is every bundled
/// district with its coordinates, for "use my location".
abstract interface class PlacesRepositoryInterface {
  Future<Either<Failure, List<ProvinceEntity>>> provinces();

  Future<Either<Failure, List<PlaceEntity>>> districts(ProvinceEntity province);

  Future<List<PlaceEntity>> located();
}
