import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';

void main() {
  test('place names, places list and the bundled default', () {
    expect(PlaceRules.title('AFYONKARAHİSAR'), 'Afyonkarahisar');
    expect(PlaceRules.title('IĞDIR'), 'Iğdır');
    expect(PlaceRules.home.label, 'Pendik / İstanbul');
    expect(
      const PlaceEntity(
        diyanetId: 1,
        district: 'ANKARA',
        province: 'ANKARA',
      ).label,
      'Ankara',
    );
    final List<Object?> places =
        (jsonDecode(File('assets/data/places.json').readAsStringSync())
                as Map<String, Object?>)['provinces']!
            as List<Object?>;
    expect(places.length, 81);
    final Map<String, Object?> ist = places
        .cast<Map<String, Object?>>()
        .firstWhere((Map<String, Object?> p) => p['name'] == 'İSTANBUL');
    expect(
      (ist['districts']! as List<Object?>).cast<Map<String, Object?>>().any(
        (Map<String, Object?> d) =>
            d['id'] == PlaceRules.home.diyanetId && d['name'] == 'PENDİK',
      ),
      isTrue,
    );
    for (final Map<String, Object?> p in places.cast<Map<String, Object?>>()) {
      expect(p['districts'], isNotEmpty, reason: '${p['name']}');
    }
  });

  test('every district has its town; a position picks the nearest', () {
    final List<Object?> places =
        (jsonDecode(File('assets/data/places.json').readAsStringSync())
                as Map<String, Object?>)['provinces']!
            as List<Object?>;
    final List<PlaceEntity> all = <PlaceEntity>[
      for (final Map<String, Object?> p in places.cast<Map<String, Object?>>())
        for (final Map<String, Object?> d
            in (p['districts']! as List<Object?>).cast<Map<String, Object?>>())
          PlaceEntity(
            diyanetId: d['id']! as int,
            district: d['name']! as String,
            province: p['name']! as String,
            latitude: (d['lat'] as num?)?.toDouble(),
            longitude: (d['lon'] as num?)?.toDouble(),
          ),
    ];
    for (final PlaceEntity p in all) {
      expect(p.latitude, inInclusiveRange(35.8, 42.2), reason: p.label);
      expect(p.longitude, inInclusiveRange(25.6, 44.9), reason: p.label);
    }
    PlaceEntity? at(double lat, double lon) =>
        PlaceRules.nearest(all, latitude: lat, longitude: lon);
    expect(at(40.8770, 29.2340)?.label, 'Pendik / İstanbul');
    expect(at(36.5440, 31.9950)?.label, 'Alanya / Antalya');
    expect(at(39.9334, 32.8597)?.label, 'Ankara');
    expect(at(41.2860, 31.4230)?.label, 'Karadeniz Ereğli / Zonguldak');
    expect(at(37.5160, 34.0460)?.label, 'Ereğli / Konya');
    expect(at(52.5200, 13.4050), isNull, reason: 'Berlin: no Diyanet district');
    expect(
      PlaceRules.distanceKm(41.0082, 28.9784, 39.9334, 32.8597),
      closeTo(350, 5),
      reason: 'İstanbul–Ankara',
    );
  });
}
