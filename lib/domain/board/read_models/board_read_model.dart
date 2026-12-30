import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/domain/board/read_models/schedule_read_model.dart';
import 'package:prayer_times_tv/domain/daily/read_models/daily_entry_read_model.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_status_read_model.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/times/read_models/day_times_read_model.dart';
import 'package:prayer_times_tv/domain/weather/read_models/weather_read_model.dart';

/// Everything one minute of the board shows: the owner's [settings], the
/// [place], [today]'s times and their [schedule], the morning prayer
/// ([fajrPrayer], minutes after midnight), the [daily] verse and hadith, the
/// official data still on the TV ([officialDaysLeft], counted up to a week
/// and a day; [lastOfficialDate]; [needsDownload] when it runs out within
/// the refresh window) the TV's [device] status and the [weather] forecast
/// (null: none that may be shown).
final class BoardReadModel extends BaseReadModel {
  const BoardReadModel({
    required this.settings,
    required this.place,
    required this.today,
    required this.schedule,
    required this.fajrPrayer,
    required this.officialDaysLeft,
    required this.device,
    required this.needsDownload,
    this.lastOfficialDate,
    this.daily,
    this.weather,
  });

  final BoardSettingsReadModel settings;
  final PlaceEntity place;
  final DayTimesReadModel today;
  final ScheduleReadModel schedule;
  final int fajrPrayer;
  final int officialDaysLeft;
  final DateTime? lastOfficialDate;
  final DailyEntryReadModel? daily;
  final DeviceStatusReadModel device;
  final bool needsDownload;
  final WeatherReadModel? weather;

  BoardReadModel copyWith({
    BoardSettingsReadModel? settings,
    DailyEntryReadModel? daily,
    DeviceStatusReadModel? device,
  }) => BoardReadModel(
    settings: settings ?? this.settings,
    place: place,
    today: today,
    schedule: schedule,
    fajrPrayer: fajrPrayer,
    officialDaysLeft: officialDaysLeft,
    lastOfficialDate: lastOfficialDate,
    daily: daily ?? this.daily,
    device: device ?? this.device,
    needsDownload: needsDownload,
    weather: weather,
  );

  @override
  List<Object?> get props => <Object?>[
    settings,
    place,
    today,
    schedule,
    fajrPrayer,
    officialDaysLeft,
    lastOfficialDate,
    daily,
    device,
    needsDownload,
    weather,
  ];
}
