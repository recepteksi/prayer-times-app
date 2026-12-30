import 'package:prayer_times_tv/core/base/base_entity.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';

/// A Diyanet place (district) the board shows times for. [district] and
/// [province] are Diyanet's own names, in upper case; [diyanetId] is the id
/// Diyanet's yearly table is published under, and so the entity's identity.
/// [label] reads "Pendik / İstanbul", a province's central district once
/// ("Ankara"). [latitude] / [longitude] (degrees) are the district's town,
/// known for the bundled lists only, so a phone's position can pick it.
///
/// Outside Türkiye [country] is the ISO code and [zone] the city's time zone
/// ("Europe/Berlin"); both are empty for a Turkish district, whose clock is
/// UTC+3 all year. Names abroad are kept as they are shown, [province] is the
/// state or empty: "Buffalo / New York", "Aalten / NL". [name] is the
/// district alone.
final class PlaceEntity extends BaseEntity {
  const PlaceEntity({
    required this.diyanetId,
    required this.district,
    required this.province,
    this.latitude,
    this.longitude,
    this.country = CharConstants.empty,
    this.zone = CharConstants.empty,
  });

  final int diyanetId;
  final String district;
  final String province;
  final double? latitude;
  final double? longitude;
  final String country;
  final String zone;

  @override
  String get id => '$diyanetId';

  bool get abroad => country.isNotEmpty;

  String get name => abroad ? district : PlaceRules.title(district);

  String get label {
    if (abroad) {
      final bool stated = province.isNotEmpty && province != district;
      return '$district / ${stated ? province : country}';
    }
    return district == province
        ? name
        : '$name / ${PlaceRules.title(province)}';
  }
}
