import 'package:flutter/foundation.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';
import 'package:prayer_times_tv/domain/times/read_models/day_times_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/date_copy.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/prayer_name_copy.dart';
import 'package:prayer_times_tv/presentation/board/pages/home/widgets/canvas/reading/quran_board.dart';

/// Everything a screen design needs. Rebuilt once a minute; only [clock]
/// ticks every second (seconds digits and countdowns listen to it).
///
/// [place]: "Pendik / İstanbul".
/// [fajrPrayer]: Morning prayer in the mosque (minutes after midnight), shown as a small badge between İmsak and Güneş (`FajrBadge`); null = not shown.
/// [quran]: The Quran designs' reader; null when the Quran is not available.
/// [count]: Number of official times shown (six).
/// [nameAt]: Name of row `i` ("Cuma" on Fridays).
/// [timeAt]: "HH:MM" of row `i`.
/// [next]: The next time, for counting down to it (on a night when the clocks change, an hour off the wall time), and its name.
/// [justEntered]: The prayer time that began under ten minutes ago, by name.
/// [announcement]: The TV's announcement text (the announcement design).
/// [weather]: The forecast (the weather slide); null = none to show.
class Board {
  const Board({
    required this.now,
    required this.clock,
    required this.today,
    required this.schedule,
    required this.place,
    this.daily,
    this.fajrPrayer,
    this.quran,
    this.announcement = CharConstants.empty,
    this.weather,
  });

  final DateTime now;
  final ValueListenable<DateTime> clock;
  final DayTimesReadModel today;
  final ScheduleReadModel schedule;

  final String place;
  final DailyEntryReadModel? daily;

  final int? fajrPrayer;

  final QuranBoard? quran;

  final String announcement;

  final WeatherReadModel? weather;

  int get count => schedule.minutes.length;

  String nameAt(int i) => prayerNameCopy(i, now);

  String timeAt(int i) => DateCopy.hhmm(schedule.minutes[i]);

  DateTime get next => schedule.next.subtract(schedule.clockChange);

  String get nextName => nameAt(schedule.nextNameIndex);

  String? get justEntered => switch (schedule.justEnteredIndex) {
    final int i => nameAt(i),
    null => null,
  };
}
