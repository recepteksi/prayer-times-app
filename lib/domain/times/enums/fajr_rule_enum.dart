import 'package:prayer_times_tv/core/constants/value_constants.dart';

/// When the morning (fajr) prayer is held in the mosque. Diyanet's
/// instruction: in winter 30 minutes after imsak ([afterImsak]), in summer 30
/// minutes before sunrise ([beforeSunrise]).
///
/// [minutes] is the prayer time in minutes after midnight, from a day's six
/// times; [fromRemote] reads the word update.json carries ("winter" /
/// "summer").
enum FajrRuleEnum {
  afterImsak,
  beforeSunrise;

  static const int _offset = 30;

  int minutes(List<int> day) => this == afterImsak
      ? day[ValueConstants.zero] + _offset
      : day[ValueConstants.one] - _offset;

  static FajrRuleEnum? fromRemote(String? word) => switch (word) {
    'winter' => afterImsak,
    'summer' => beforeSunrise,
    _ => null,
  };
}
