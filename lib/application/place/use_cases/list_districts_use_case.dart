import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';

/// The districts of a province for the location menu.
@injectable
final class ListDistrictsUseCase {
  const ListDistrictsUseCase(this._places);

  final PlacesRepositoryInterface _places;

  Future<Either<Failure, List<PlaceEntity>>> call(ProvinceEntity province) =>
      _places.districts(province);
}
