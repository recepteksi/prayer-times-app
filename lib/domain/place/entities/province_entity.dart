import 'package:prayer_times_tv/core/base/base_entity.dart';

/// A province with Diyanet's id, needed to list its districts.
final class ProvinceEntity extends BaseEntity {
  const ProvinceEntity({required this.diyanetId, required this.name});

  final int diyanetId;
  final String name;

  @override
  String get id => '$diyanetId';
}
