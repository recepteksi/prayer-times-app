import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/places_repository_interface.dart';

/// The countries for the location menu, Türkiye first.
@injectable
final class ListCountriesUseCase {
  const ListCountriesUseCase(this._places);

  final PlacesRepositoryInterface _places;

  Future<List<CountryEntity>> call() => _places.countries();
}
