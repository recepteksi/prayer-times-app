import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/times/enums/fajr_rule_enum.dart';
import 'package:prayer_times_tv/domain/update/enums/app_store_enum.dart';
import 'package:prayer_times_tv/domain/update/enums/update_result_enum.dart';

/// The answer of one update check: its [result], the newer [version] when
/// there is one, the TV's diagnosis [why] it could not install, and the
/// morning-prayer rule update.json published ([fajrRule], null when absent)
/// and, for [UpdateResultEnum.inStore], the [store] holding it.
final class UpdateCheckReadModel extends BaseReadModel {
  const UpdateCheckReadModel({
    required this.result,
    this.version = CharConstants.empty,
    this.why = CharConstants.empty,
    this.fajrRule,
    this.store = AppStoreEnum.none,
  });

  final UpdateResultEnum result;
  final String version;
  final String why;
  final FajrRuleEnum? fajrRule;
  final AppStoreEnum store;

  @override
  List<Object?> get props => <Object?>[result, version, why, fajrRule, store];
}
