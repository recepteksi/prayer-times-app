import 'package:either_dart/either.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';

/// Diyanet's places for the location menu: the [countries] (Türkiye first),
/// a country's [provinces] and a province's [districts]. For Türkiye
/// Diyanet's live list comes first, the copy bundled in the app when offline;
/// other countries come from the bundled list, which alone knows their time
/// zones. [located] is every bundled place with its coordinates, for "use my
/// location".
abstract interface class PlacesRepositoryInterface {
  Future<List<CountryEntity>> countries();

  Future<Either<Failure, List<ProvinceEntity>>> provinces(
    CountryEntity country,
  );

  Future<Either<Failure, List<PlaceEntity>>> districts(ProvinceEntity province);

  Future<List<PlaceEntity>> located();
}
