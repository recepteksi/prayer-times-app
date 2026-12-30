import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/application/weather/use_cases/sync_weather_use_case.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/settings/rules/slideshow_rules.dart';

/// The forecast behind the weather slide. No timer: the board's one-second
/// tick calls [maybeSync], which asks the internet only on a TV whose running
/// slideshow has a weather slide, when the forecast is due (once an hour),
/// one request at a time, and [_retry] after a try that failed. A new place
/// is asked for at once. Quiet: without a forecast the slide is skipped.
@injectable
class WeatherPart {
  WeatherPart(this._sync);

  static const Duration _retry = Duration(minutes: 5);

  final SyncWeatherUseCase _sync;
  late final HomeCubit _home;
  bool _busy = false;
  DateTime? _triedAt;
  PlaceEntity? _triedFor;

  void attach(HomeCubit home) => _home = home;

  Future<void> maybeSync(DateTime at) async {
    if (_busy ||
        !_home.state.board.device.tv ||
        !SlideshowRules.hasWeather(_home.settings.slideshow)) {
      return;
    }
    final PlaceEntity place = _home.state.board.place;
    final DateTime? tried = _triedAt;
    final bool waiting =
        tried != null &&
        _triedFor == place &&
        at.difference(tried).abs() < _retry;
    if (waiting || !_sync.due(place, at)) return;
    _busy = true;
    _triedAt = at;
    _triedFor = place;
    final bool fresh = await _sync(place, now: at);
    _busy = false;
    if (fresh) _home.emitBoard();
  }
}
