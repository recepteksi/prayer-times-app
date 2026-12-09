import 'package:prayer_times_tv/domain/settings/enums/fajr_mode_enum.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// The menu's morning-prayer row: the mode, and under "Otomatik" the rule
/// update.json last sent.
String fajrModeCopy(BoardSettingsReadModel s) {
  String rule(FajrRuleEnum r) => r == FajrRuleEnum.afterImsak
      ? strings.fajrRuleAfterImsak
      : strings.fajrRuleBeforeSunrise;
  return strings.fajrRule(
    s.fajrMode == FajrModeEnum.auto
        ? strings.fajrRuleAuto(rule(s.fajrRemote))
        : rule(s.fajrRule),
  );
}
