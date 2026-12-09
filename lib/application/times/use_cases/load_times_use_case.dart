import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/daily/interfaces/daily_repository_interface.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/times/interfaces/times_repository_interface.dart';

/// Before the first frame: the chosen place's tables and the daily content,
/// then old years and unused places off the TV's small storage.
@injectable
final class LoadTimesUseCase {
  const LoadTimesUseCase(this._times, this._daily, this._settings);

  final TimesRepositoryInterface _times;
  final DailyRepositoryInterface _daily;
  final SettingsRepositoryInterface _settings;

  Future<void> call({required DateTime now}) async {
    await Future.wait(<Future<void>>[
      _times.load(_settings.read().place),
      _daily.load(),
    ]);
    _times.cleanUp(now);
  }
}
