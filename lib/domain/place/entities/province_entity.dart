import 'package:prayer_times_tv/core/base/base_entity.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';

/// A province with Diyanet's id, needed to list its districts. Outside
/// Türkiye it is a state of [country] (its ISO code; empty for Türkiye), its
/// [name] empty when Diyanet lists the country's cities without states.
/// [label] is the name as it is written on screen.
final class ProvinceEntity extends BaseEntity {
  const ProvinceEntity({
    required this.diyanetId,
    required this.name,
    this.country = CharConstants.empty,
  });

  final int diyanetId;
  final String name;
  final String country;

  @override
  String get id => '$diyanetId';

  String get label => country.isEmpty ? PlaceRules.title(name) : name;
}
