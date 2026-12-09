import 'package:prayer_times_tv/domain/board/rules/text_case_rules.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// The lists the ARB format has no notion of: [months], [weekdays] (Monday
/// first, like `DateTime.weekday`) and [prayers] (imsak, sunrise, dhuhr,
/// asr, maghrib, isha). [upper] follows the language's rules: Turkish and
/// Azerbaijani keep the dot (i → İ, ı → I). [onOff] names a switch's state.
extension StringLists on AppLocalizations {
  List<String> get months => <String>[
    monthJanuary,
    monthFebruary,
    monthMarch,
    monthApril,
    monthMay,
    monthJune,
    monthJuly,
    monthAugust,
    monthSeptember,
    monthOctober,
    monthNovember,
    monthDecember,
  ];

  List<String> get weekdays => <String>[
    weekdayMonday,
    weekdayTuesday,
    weekdayWednesday,
    weekdayThursday,
    weekdayFriday,
    weekdaySaturday,
    weekdaySunday,
  ];

  List<String> get prayers => <String>[
    prayerFajr,
    prayerSunrise,
    prayerDhuhr,
    prayerAsr,
    prayerMaghrib,
    prayerIsha,
  ];

  String onOff({required bool value}) => value ? on : off;

  String upper(String text) => localeName == 'tr' || localeName == 'az'
      ? TextCaseRules.upperTurkish(text)
      : text.toUpperCase();
}
