import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:prayer_times_tv/domain/times/interfaces/times_repository_interface.dart';

/// Moves the board to [PlaceEntity] `next` only once its official table is
/// on the TV (Diyanet gives no coordinates for an offline calculation), so
/// the board never shows another place's times; then remembers it.
@injectable
final class ChangePlaceUseCase {
  const ChangePlaceUseCase(this._times, this._settings);

  final TimesRepositoryInterface _times;
  final SettingsRepositoryInterface _settings;

  Future<Either<Failure, int>> call(
    PlaceEntity next, {
    required DateTime now,
  }) async {
    final Either<Failure, int> result = await _times.switchTo(next);
    if (result.isRight) {
      _times.cleanUp(now);
      _settings.write(_settings.read().copyWith(place: next));
    }
    return result;
  }
}
