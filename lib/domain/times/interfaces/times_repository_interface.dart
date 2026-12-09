import 'package:either_dart/either.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/times/read_models/day_times_read_model.dart';

/// Diyanet's yearly tables for the chosen [place]: bundled, downloaded and
/// stored on the TV, with estimates outside them.
///
/// [load] reads the place's tables; [forDate] never fails (an estimate stands
/// in); [lastOfficialDate] is null with no table. [download] fetches the
/// place's current table and answers the days saved. [switchTo] changes the
/// place only once its table is on the device, answering the days downloaded
/// (0 when an existing table was used offline). [cleanUp] deletes tables
/// nobody needs any more and answers how many.
abstract interface class TimesRepositoryInterface {
  PlaceEntity get place;

  DateTime? get lastOfficialDate;

  Future<void> load(PlaceEntity place);

  bool needsDownload(DateTime today);

  int officialDaysLeft(DateTime today, {required int max});

  DayTimesReadModel forDate(DateTime date);

  Future<Either<Failure, int>> download();

  Future<Either<Failure, int>> switchTo(PlaceEntity next);

  int cleanUp(DateTime today);
}
