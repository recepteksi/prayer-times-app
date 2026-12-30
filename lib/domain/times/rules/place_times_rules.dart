import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/times/rules/prayer_calc_rules.dart';
import 'package:prayer_times_tv/domain/times/rules/times_rules.dart';

/// `TimesRules` for one place. [table]: a day as Diyanet published it, isha
/// after midnight running on, moved onto the city's clock when it was written
/// on another (abroad, where the position is known). [estimate]: a day no
/// table covers. `zoneOffset` is `ZonesInterface.offset`, asked at noon.
final class PlaceTimesRules {
  PlaceTimesRules(this._place, this._zoneOffset);

  static const Duration _noon = Duration(hours: 12);

  final PlaceEntity _place;
  final Duration Function(String zone, DateTime instant) _zoneOffset;
  late final PrayerCalcRules? _own = switch (_place) {
    PlaceEntity(
      abroad: true,
      latitude: final double latitude,
      longitude: final double longitude,
    ) =>
      PrayerCalcRules.istanbul.at(latitude, longitude),
    _ => null,
  };

  Duration _offset(DateTime day) => _zoneOffset(_place.zone, day.add(_noon));

  List<int> table(DateTime day, List<int> published) {
    final List<int> minutes = TimesRules.ascending(published);
    final PrayerCalcRules? own = _own;
    return own == null
        ? minutes
        : TimesRules.onClock(minutes, TimesRules.calculated(day, own, _offset));
  }

  List<int> estimate(
    DateTime day,
    Iterable<int> years,
    List<int>? Function(DateTime day) official,
  ) => TimesRules.estimate(
    day,
    years,
    official,
    calc: _own ?? PrayerCalcRules.istanbul,
    offset: _place.abroad ? _offset : null,
  );
}
