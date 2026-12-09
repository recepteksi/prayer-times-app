import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';

/// The menu's morning-prayer setting. [auto] follows the rule published in
/// update.json (the last one received is kept, so it works offline);
/// [winter] and [summer] fix it by hand. [fixed] is the rule a hand setting
/// names, null for [auto].
enum FajrModeEnum {
  auto,
  winter,
  summer;

  FajrRuleEnum? get fixed => switch (this) {
    auto => null,
    winter => FajrRuleEnum.afterImsak,
    summer => FajrRuleEnum.beforeSunrise,
  };
}
