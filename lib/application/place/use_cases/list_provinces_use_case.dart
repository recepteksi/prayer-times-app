import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';

/// A country's provinces (or states) for the location menu.
@injectable
final class ListProvincesUseCase {
  const ListProvincesUseCase(this._places);

  final PlacesRepositoryInterface _places;

  Future<Either<Failure, List<ProvinceEntity>>> call(CountryEntity country) =>
      _places.provinces(country);
}
