import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/use_cases/read_clock_use_case.dart';
import 'package:prayer_times_tv/domain/daily/interfaces/daily_repository_interface.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/interfaces/zones_interface.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/times/interfaces/times_repository_interface.dart';

/// Before the first frame: the chosen place's time zone, its tables and the daily content,
/// then old years and unused places off the TV's small storage.
@injectable
final class LoadTimesUseCase {
  const LoadTimesUseCase(
    this._times,
    this._daily,
    this._settings,
    this._zones,
    this._clock,
  );

  final TimesRepositoryInterface _times;
  final DailyRepositoryInterface _daily;
  final SettingsRepositoryInterface _settings;
  final ZonesInterface _zones;
  final ReadClockUseCase _clock;

  Future<void> call({required DateTime instant}) async {
    final PlaceEntity place = _settings.read().place;
    if (place.abroad) await _zones.load();
    await Future.wait(<Future<void>>[_times.load(place), _daily.load()]);
    _times.cleanUp(_clock(instant));
  }
}
