import 'dart:async';
import 'dart:typed_data';

import 'package:either_dart/either.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/background/use_cases/list_backgrounds_use_case.dart';
import 'package:prayer_times_tv/application/background/use_cases/load_background_preview_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/list_countries_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/list_districts_use_case.dart';
import 'package:prayer_times_tv/application/place/use_cases/list_provinces_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/change_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/refresh_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/list_tvs_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/core/failure/failure.dart';
import 'package:prayer_times_tv/domain/background/read_models/background_option_read_model.dart';
import 'package:prayer_times_tv/domain/place/entities/country_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/place_entity.dart';
import 'package:prayer_times_tv/domain/place/entities/province_entity.dart';
import 'package:prayer_times_tv/domain/place/rules/place_rules.dart';
import 'package:prayer_times_tv/domain/quran/interfaces/quran_session_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';

part 'manage_tv_state.dart';

/// A TV managed from the phone. [start] shows it as kept and asks it for its
/// last report; [refresh] (the owner's tap) asks again and says whether the
/// report came; [change] sends a change (shown at once, marked as on its way)
/// and then follows it: the TV's report is asked for every
/// `RemoteRules.followEvery` until it says done (at most
/// `RemoteRules.followFor`; this screen's only timer, gone with it). The pickers read the
/// phone's own lists, the same as the TV's: [countries] (Türkiye alone when
/// the TV's version knows no other), [provinces] and [districts],
/// [backgrounds] (the site's photos) with their [preview]s, and [quran]'s reciters (null: no Quran
/// on this device).
@injectable
class ManageTvCubit extends Cubit<ManageTvState> {
  ManageTvCubit(
    this._list,
    this._refresh,
    this._change,
    this._countries,
    this._provinces,
    this._districts,
    this._backgrounds,
    this._preview,
    QuranSessionInterface quran,
  ) : quran = quran.available ? quran : null,
      super(const ManageTvShownState());

  final ListTvsUseCase _list;
  final RefreshTvUseCase _refresh;
  final ChangeTvUseCase _change;
  final ListCountriesUseCase _countries;
  final ListProvincesUseCase _provinces;
  final ListDistrictsUseCase _districts;
  final ListBackgroundsUseCase _backgrounds;
  final LoadBackgroundPreviewUseCase _preview;
  final QuranSessionInterface? quran;
  String _tvId = CharConstants.empty;
  int _asked = ValueConstants.zero;
  Timer? _follow;
  DateTime? _followUntil;

  Future<void> start(String tvId) async {
    _tvId = tvId;
    _emit(ManageTvShownState(tv: _kept()));
    await _ask();
  }

  Future<void> refresh() async {
    _asked++;
    final DateTime? before = _kept()?.checkedAt;
    final LinkedTvReadModel? tv = await _ask();
    final bool heard = tv?.checkedAt != null && tv?.checkedAt != before;
    _emit(ManageTvShownState(tv: tv ?? _kept(), heard: heard, asked: _asked));
  }

  Future<LinkedTvReadModel?> _ask() async {
    _emit(ManageTvShownState(tv: _kept(), refreshing: true));
    final LinkedTvReadModel? tv = await _refresh(_tvId, now: DateTime.now());
    _emit(ManageTvShownState(tv: tv ?? _kept()));
    return tv;
  }

  Future<void> change(Map<String, Object?> patch) async {
    final bool sent = await _change(_tvId, patch);
    _emit(ManageTvShownState(tv: _kept(), failed: !sent));
    if (!sent) return;
    _followUntil = DateTime.now().add(RemoteRules.followFor);
    _follow ??= Timer.periodic(RemoteRules.followEvery, (_) => _check());
  }

  Future<void> _check() async {
    final DateTime? until = _followUntil;
    final LinkedTvReadModel? tv = await _refresh(_tvId, now: DateTime.now());
    if (isClosed) return;
    _emit(ManageTvShownState(tv: tv ?? _kept()));
    if (tv == null ||
        !tv.busy ||
        until == null ||
        DateTime.now().isAfter(until)) {
      _follow?.cancel();
      _follow = null;
    }
  }

  @override
  Future<void> close() {
    _follow?.cancel();
    return super.close();
  }

  Future<List<CountryEntity>> countries() async =>
      _kept()?.settings[SettingsMapRules.abroadKey] == true
      ? _countries()
      : const <CountryEntity>[PlaceRules.turkey];

  Future<Either<Failure, List<ProvinceEntity>>> provinces(
    CountryEntity country,
  ) => _provinces(country);

  Future<Either<Failure, List<PlaceEntity>>> districts(
    ProvinceEntity province,
  ) => _districts(province);

  Future<List<BackgroundOptionReadModel>> backgrounds() => _backgrounds();

  Future<Uint8List?> preview(BackgroundOptionReadModel option) =>
      _preview(option);

  LinkedTvReadModel? _kept() =>
      _list().where((LinkedTvReadModel t) => t.tvId == _tvId).firstOrNull;

  void _emit(ManageTvShownState next) {
    if (!isClosed) emit(next);
  }
}
