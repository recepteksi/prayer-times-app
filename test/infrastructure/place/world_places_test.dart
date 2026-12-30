import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/infrastructure/network/diyanet_client.dart';
import 'package:prayer_times_tv/infrastructure/place/repositories/places_repository.dart';
import 'package:prayer_times_tv/infrastructure/place/services/zones_service.dart';
import 'package:timezone/timezone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every city abroad has a name, a known time zone and one id', () async {
    final PlacesRepository places = PlacesRepository(DiyanetClient());
    await ZonesService().load();
    final List<CountryEntity> countries = await places.countries();
    expect(countries.first, PlaceRules.turkey);
    expect(countries.length, greaterThan(195));
    final Set<int> ids = <int>{};
    for (final CountryEntity c in countries.skip(1)) {
      expect(c.name, isNotEmpty);
      expect(c.nameEn, isNotEmpty);
      final List<ProvinceEntity> states = (await places.provinces(c)).right;
      expect(states, isNotEmpty, reason: c.nameEn);
      for (final ProvinceEntity s in states) {
        expect(s.name.isEmpty, states.length == 1, reason: c.nameEn);
        for (final PlaceEntity p in (await places.districts(s)).right) {
          expect(p.abroad, isTrue);
          expect(p.name, isNotEmpty);
          expect(timeZoneDatabase.locations, contains(p.zone));
          expect(ids.add(p.diyanetId), isTrue, reason: p.label);
          expect(p.latitude == null, p.longitude == null);
        }
      }
    }
    expect(ids.length, greaterThan(7000));
  });

  test('"use my location" finds the city abroad', () async {
    final List<PlaceEntity> all = await PlacesRepository(DiyanetClient())
        .located();
    String? at(double lat, double lon) =>
        PlaceRules.nearest(all, latitude: lat, longitude: lon)?.label;
    expect(at(52.52, 13.405), 'Berlin / DE');
    expect(at(40.713, -74.006), 'New York / US');
    expect(at(40.877, 29.234), 'Pendik / İstanbul');
    expect(at(0, -30), isNull, reason: 'the open sea');
  });
}
