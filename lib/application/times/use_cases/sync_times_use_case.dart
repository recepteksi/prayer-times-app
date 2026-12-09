import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/times/interfaces/times_repository_interface.dart';

/// Downloads the place's yearly table and tidies the storage. Answers the
/// days saved and whether the data grew; a table that is the same year again
/// (late December, the next year not published yet) does not grow it.
@injectable
final class SyncTimesUseCase {
  const SyncTimesUseCase(this._times);

  final TimesRepositoryInterface _times;

  Future<Either<Failure, ({int days, bool grew, bool upToDate})>> call({
    required DateTime now,
  }) async {
    final DateTime? before = _times.lastOfficialDate;
    final Either<Failure, int> result = await _times.download();
    return switch (result) {
      Left(:final Failure value) =>
        Left<Failure, ({int days, bool grew, bool upToDate})>(value),
      Right(:final int value) => () {
        _times.cleanUp(now);
        return Right<Failure, ({int days, bool grew, bool upToDate})>((
          days: value,
          grew: _times.lastOfficialDate != before,
          upToDate: !_times.needsDownload(now),
        ));
      }(),
    };
  }
}
