import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/times/enums/times_source_enum.dart';

/// One day's six times for the chosen place.
///
/// [date] is the calendar day (UTC fields only); [minutes] holds imsak,
/// sunrise, dhuhr, asr, maghrib and isha in minutes after midnight; [hijri]
/// is Diyanet's Hijri date, absent for an estimated day. [at] is time `index`
/// as a moment on [date].
final class DayTimesReadModel extends BaseReadModel {
  const DayTimesReadModel({
    required this.date,
    required this.minutes,
    required this.source,
    this.hijri,
  });

  final DateTime date;
  final List<int> minutes;
  final TimesSourceEnum source;
  final String? hijri;

  DateTime at(int index) => date.add(Duration(minutes: minutes[index]));

  @override
  List<Object?> get props => <Object?>[date, minutes, source, hijri];
}
