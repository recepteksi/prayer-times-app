import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// Official time `index` (0 imsak … 5 isha) by name on `day`; dhuhr is
/// "Cuma" on Fridays.
String prayerNameCopy(int index, DateTime day) =>
    index == 2 && day.weekday == DateTime.friday
    ? strings.fridayPrayer
    : strings.prayers[index];
