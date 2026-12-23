import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

/// Dates and times as the board writes them: [two] digits, [hhmm] from
/// minutes after midnight, the [long] date ("5 Aralık 2026"),
/// the date with its time ([moment]), the [weekday].
abstract final class DateCopy {
  static const int _minutesPerHour = 60;
  static const int _hoursPerDay = 24;

  static String two(int n) => n.toString().padLeft(2, '0');

  static String hhmm(int minutes) =>
      '${two(minutes ~/ _minutesPerHour % _hoursPerDay)}:${two(minutes % _minutesPerHour)}';

  static String long(DateTime d) =>
      '${d.day} ${strings.months[d.month - 1]} ${d.year}';

  static String moment(DateTime d) =>
      '${long(d)} ${hhmm(d.hour * _minutesPerHour + d.minute)}';

  static String weekday(DateTime d) => strings.weekdays[d.weekday - 1];
}
