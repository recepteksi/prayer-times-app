import 'dart:math' as math;

import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';

/// What a place is called and which one the board starts with.
///
/// [home] is the owner's mosque, Pendik / İstanbul, whose table ships in the
/// APK; [turkey] is its country, first in the list. [title] turns Diyanet's "AFYONKARAHİSAR" into "Afyonkarahisar" with
/// Turkish dotted and dotless i. [nearest] picks the district whose town is
/// closest to a position (great-circle distance), or null when even that is
/// farther than [nearestLimitKm].
abstract final class PlaceRules {
  static const double nearestLimitKm = 80;
  static const double _earthDiameterKm = 12742;
  static const double _degreesInHalfTurn = 180;

  static const PlaceEntity home = PlaceEntity(
    diyanetId: 9545,
    district: 'PENDİK',
    province: 'İSTANBUL',
  );

  static const CountryEntity turkey = CountryEntity(
    diyanetId: 2,
    code: 'TR',
    name: 'Türkiye',
    nameEn: 'Türkiye',
  );

  static String title(String name) {
    final String lower = name
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase();
    return lower.splitMapJoin(
      RegExp(r'[^\s\-/()]+'),
      onMatch: (Match m) {
        final String word = m.group(0)!;
        final String first = word[0] == 'i'
            ? 'İ'
            : (word[0] == 'ı' ? 'I' : word[0].toUpperCase());
        return first + word.substring(1);
      },
    );
  }

  static PlaceEntity? nearest(
    Iterable<PlaceEntity> places, {
    required double latitude,
    required double longitude,
  }) {
    PlaceEntity? best;
    double bestKm = double.infinity;
    for (final PlaceEntity p in places) {
      final double? lat = p.latitude;
      final double? lon = p.longitude;
      if (lat == null || lon == null) continue;
      final double km = distanceKm(latitude, longitude, lat, lon);
      if (km < bestKm) {
        bestKm = km;
        best = p;
      }
    }
    return bestKm <= nearestLimitKm ? best : null;
  }

  static double distanceKm(double lat1, double lon1, double lat2, double lon2) {
    double rad(double degrees) => degrees * math.pi / _degreesInHalfTurn;
    final double dLat = rad(lat2 - lat1) / 2;
    final double dLon = rad(lon2 - lon1) / 2;
    final double h =
        math.sin(dLat) * math.sin(dLat) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.sin(dLon) *
            math.sin(dLon);
    return _earthDiameterKm * math.asin(math.sqrt(h));
  }
}
