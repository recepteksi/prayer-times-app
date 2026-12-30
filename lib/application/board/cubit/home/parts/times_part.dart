import 'package:either_dart/either.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/application/device/use_cases/check_online_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/change_place_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/list_countries_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/list_districts_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/list_provinces_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/locate_place_use_case.dart';
import 'package:prayer_times_tv/application/times/use_cases/sync_times_use_case.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/board/enums/board_menu_enum.dart';
import 'package:prayer_times_tv/domain/board/enums/board_message_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_message_read_model.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';

/// The board's times and place. [maybeSync] (each new minute) downloads the
/// times when the stored data runs out, online, not tried recently: every
/// [_syncRetryGrew] after a new year arrived, [_syncRetrySame] when it was the
/// same year again, [_syncRetryFailed] after a failure. [syncNow]: the menu's
/// "update now", unless a download runs. [changePlace] switches only after
/// the new place's official table is downloaded. [locatePlace]: "use my
/// location": the device's position → the nearest district → [changePlace].
@injectable
class TimesPart {
  TimesPart(
    this._syncTimes,
    this._changePlace,
    this._locatePlace,
    this._listCountries,
    this._listProvinces,
    this._listDistricts,
    this._online,
  );

  static const Duration _syncRetryGrew = Duration(hours: 6);
  static const Duration _syncRetrySame = Duration(hours: 24);
  static const Duration _syncRetryFailed = Duration(minutes: 30);

  final SyncTimesUseCase _syncTimes;
  final ChangePlaceUseCase _changePlace;
  final LocatePlaceUseCase _locatePlace;
  final ListCountriesUseCase _listCountries;
  final ListProvincesUseCase _listProvinces;
  final ListDistrictsUseCase _listDistricts;
  final CheckOnlineUseCase _online;
  late final HomeCubit _home;
  DateTime _nextSyncAt = DateTime.fromMillisecondsSinceEpoch(
    ValueConstants.zero,
  );
  bool _locating = false;

  void attach(HomeCubit home) => _home = home;

  Future<void> maybeSync() async {
    if (_home.state.status.syncing ||
        !_home.state.board.needsDownload ||
        DateTime.now().isBefore(_nextSyncAt)) {
      return;
    }
    if (await _online()) await _sync(manual: false);
  }

  Future<void> syncNow() async {
    if (!_home.state.status.syncing) await _sync(manual: true);
  }

  Future<void> _sync({required bool manual}) async {
    if (_home.isClosed) return;
    _home.emitStatus(_home.state.status.copyWith(syncing: true));
    if (manual) {
      _home.say(const BoardMessageReadModel(BoardMessageEnum.downloading));
    }
    final Either<Failure, ({int days, bool grew, bool upToDate})> result =
        await _syncTimes(now: _home.now);
    if (_home.isClosed) return;
    switch (result) {
      case Left():
        _nextSyncAt = DateTime.now().add(_syncRetryFailed);
        _home.say(const BoardMessageReadModel(BoardMessageEnum.downloadFailed));
      case Right(:final ({int days, bool grew, bool upToDate}) value):
        _nextSyncAt = DateTime.now().add(
          value.grew ? _syncRetryGrew : _syncRetrySame,
        );
        _home.say(
          value.grew || value.upToDate
              ? BoardMessageReadModel(
                  BoardMessageEnum.daysSaved,
                  count: value.days,
                )
              : const BoardMessageReadModel(BoardMessageEnum.alreadyUpToDate),
        );
    }
    _home.emitStatus(_home.state.status.copyWith(syncing: false));
    _home.emitBoard();
  }

  Future<List<CountryEntity>> countries() => _listCountries();

  Future<Either<Failure, List<ProvinceEntity>>> provinces(
    CountryEntity country,
  ) => _listProvinces(country);

  Future<Either<Failure, List<PlaceEntity>>> districts(
    ProvinceEntity province,
  ) => _listDistricts(province);

  Future<void> changePlace(PlaceEntity next, {bool menu = true}) async {
    if (menu) _home.showMenu(BoardMenuEnum.settings);
    if (next == _home.state.board.place || _home.state.status.syncing) return;
    _home.emitStatus(_home.state.status.copyWith(syncing: true));
    _home.say(
      BoardMessageReadModel(
        BoardMessageEnum.placeDownloading,
        detail: next.label,
      ),
    );
    final Either<Failure, int> result = await _changePlace(
      next,
      now: _home.now,
    );
    if (_home.isClosed) return;
    if (result.isRight) {
      _nextSyncAt = DateTime.fromMillisecondsSinceEpoch(ValueConstants.zero);
      _home.syncClock();
    }
    _home.emitStatus(_home.state.status.copyWith(syncing: false));
    _home.emitBoard(settings: _home.settings);
    _home.say(
      BoardMessageReadModel(
        result.isRight
            ? BoardMessageEnum.placeChanged
            : BoardMessageEnum.placeNeedsInternet,
        detail: next.label,
      ),
    );
  }

  Future<void> locatePlace() async {
    if (_locating || _home.state.status.syncing) return;
    _locating = true;
    _home.say(const BoardMessageReadModel(BoardMessageEnum.locating));
    final Either<Failure, PlaceEntity> found = await _locatePlace();
    _locating = false;
    if (_home.isClosed) return;
    switch (found) {
      case Left<Failure, PlaceEntity>(value: final Failure f):
        _home.say(
          BoardMessageReadModel(BoardMessageEnum.ofLocation(f.messageKey)),
        );
      case Right<Failure, PlaceEntity>(value: final PlaceEntity place)
          when place == _home.state.board.place:
        _home.say(
          BoardMessageReadModel(
            BoardMessageEnum.locationSame,
            detail: place.label,
          ),
        );
      case Right<Failure, PlaceEntity>(value: final PlaceEntity place):
        await changePlace(place);
    }
  }
}
