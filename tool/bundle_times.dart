import 'dart:io';

import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/infrastructure/network/diyanet_client.dart';

/// Turns a saved Diyanet place page into the bundled table JSON.
/// Run: `dart run tool/bundle_times.dart page.html 9545 PENDİK İSTANBUL > assets/data/times_9545.json`
void main(List<String> args) {
  const int fullYear = 365;
  final List<Map<String, Object>> days = DiyanetClient.parseYearlyTable(
    File(args[0]).readAsStringSync(),
  );
  if (days.length < fullYear) {
    throw StateError('Only ${days.length} days parsed');
  }
  final PlaceEntity place = PlaceEntity(
    diyanetId: int.parse(args[1]),
    district: args[2],
    province: args[3],
  );
  stdout.write(DiyanetClient.tableJson(place, days));
}
