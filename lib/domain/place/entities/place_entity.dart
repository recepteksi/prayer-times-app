import 'package:prayer_times_tv/core/base/base_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';

/// A Diyanet place (district) the board shows times for. [district] and
/// [province] are Diyanet's own names, in upper case; [diyanetId] is the id
/// Diyanet's yearly table is published under, and so the entity's identity.
/// [label] reads "Pendik / İstanbul", a province's central district once
/// ("Ankara"). [latitude] / [longitude] (degrees) are the district's town,
/// known for the bundled list only, so a phone's position can pick it.
final class PlaceEntity extends BaseEntity {
  const PlaceEntity({
    required this.diyanetId,
    required this.district,
    required this.province,
    this.latitude,
    this.longitude,
  });

  final int diyanetId;
  final String district;
  final String province;
  final double? latitude;
  final double? longitude;

  @override
  String get id => '$diyanetId';

  String get label => district == province
      ? PlaceRules.title(province)
      : '${PlaceRules.title(district)} / ${PlaceRules.title(province)}';
}
