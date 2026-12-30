import 'package:prayer_times_tv/core/base/base_entity.dart';

/// A country of Diyanet's list: its [diyanetId], ISO [code] and its [name] in
/// Turkish and in English ([nameEn]).
final class CountryEntity extends BaseEntity {
  const CountryEntity({
    required this.diyanetId,
    required this.code,
    required this.name,
    required this.nameEn,
  });

  final int diyanetId;
  final String code;
  final String name;
  final String nameEn;

  @override
  String get id => '$diyanetId';
}
