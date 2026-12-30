import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/use_cases/read_clock_use_case.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_read_model.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';
import 'package:prayer_times_tv/domain/board/rules/schedule_rules.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/times/interfaces/times_repository_interface.dart';
import 'package:prayer_times_tv/domain/times/read_models/day_times_read_model.dart';
import 'package:prayer_times_tv/domain/times/rules/times_rules.dart';
import 'package:prayer_times_tv/domain/weather/interfaces/weather_repository_interface.dart';
import 'package:prayer_times_tv/domain/weather/rules/weather_rules.dart';

/// Builds the minute's board for `now`: today's times, their schedule, the
/// morning prayer by the rule in effect, and how much official data is left
/// and the forecast on the device, if it is still fit to show.
/// The `device` status and the `daily` entry come from the caller, which
/// fetches them less often.
@injectable
final class ReadBoardUseCase {
  const ReadBoardUseCase(
    this._times,
    this._settings,
    this._weather,
    this._clock,
  );

  final TimesRepositoryInterface _times;
  final SettingsRepositoryInterface _settings;
  final WeatherRepositoryInterface _weather;
  final ReadClockUseCase _clock;

  BoardReadModel call({
    required DateTime now,
    required DeviceStatusReadModel device,
    DailyEntryReadModel? daily,
  }) {
    final BoardSettingsReadModel settings = _settings.read();
    final DayTimesReadModel today = _times.forDate(now);
    final DateTime tomorrowImsak = _times
        .forDate(today.date.add(const Duration(days: ValueConstants.one)))
        .at(ValueConstants.zero);
    final ScheduleReadModel schedule = ScheduleRules.compute(
      now,
      today,
      tomorrowImsak,
      yesterday: _times.forDate(
        today.date.subtract(const Duration(days: ValueConstants.one)),
      ),
    );
    return BoardReadModel(
      settings: settings,
      place: _times.place,
      today: today,
      schedule: schedule.withClockChange(_clock.change(now, schedule.next)),
      fajrPrayer: settings.fajrRule.minutes(today.minutes),
      officialDaysLeft: _times.officialDaysLeft(
        now,
        max: TimesRules.noticeDays + ValueConstants.one,
      ),
      lastOfficialDate: _times.lastOfficialDate,
      needsDownload: _times.needsDownload(now),
      daily: daily,
      device: device,
      weather: WeatherRules.at(_weather.read(_times.place), now),
    );
  }
}
