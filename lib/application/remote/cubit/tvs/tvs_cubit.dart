import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/device/use_cases/scan_code_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/refresh_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/forget_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/link_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/list_tvs_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/tvs/rename_tv_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/device/enums/scan_result_enum.dart';
import 'package:prayer_times_tv/domain/device/read_models/device_scan_read_model.dart';
import 'package:prayer_times_tv/domain/remote/enums/link_result_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

part 'tvs_state.dart';

/// The phone's list of TVs. [refresh] asks every TV for its last report
/// (on opening, and from the screen's button); [link] adds a TV from its
/// pairing code (read by [scan] with the camera inside the app, opened from
/// an older TV's site link, or pasted); [forget] takes one
/// off the phone; [rename] names one on this phone. While a TV still has to accept this phone, its answer is
/// asked for every `RemoteRules.followEvery` (at most `RemoteRules.pairFor`,
/// this screen's only timer), and the "request sent" note goes once the TV
/// answered.
@injectable
class TvsCubit extends Cubit<TvsState> {
  TvsCubit(
    this._list,
    this._link,
    this._refresh,
    this._forget,
    this._rename,
    this._scan,
  ) : super(TvsShownState(tvs: _list(), canScan: _scan.canScan));

  final ListTvsUseCase _list;
  final LinkTvUseCase _link;
  final RefreshTvUseCase _refresh;
  final ForgetTvUseCase _forget;
  final RenameTvUseCase _rename;
  final ScanCodeUseCase _scan;
  Timer? _follow;
  DateTime? _followUntil;

  TvsShownState get _shown => switch (state) {
    final TvsShownState s => s,
  };

  Future<void> refresh() async {
    _show(busy: true);
    final DateTime now = DateTime.now();
    for (final LinkedTvReadModel tv in _list()) {
      if (tv.status != LinkedTvStatusEnum.removed) {
        await _refresh(tv.tvId, now: now);
      }
      if (isClosed) return;
    }
    _show(busy: false);
    _watch();
  }

  void _watch() {
    if (!_list().any(_waiting)) return;
    _followUntil = DateTime.now().add(RemoteRules.pairFor);
    _follow ??= Timer.periodic(RemoteRules.followEvery, (_) => _check());
  }

  static bool _waiting(LinkedTvReadModel t) =>
      t.status == LinkedTvStatusEnum.waiting;

  Future<void> _check() async {
    final DateTime now = DateTime.now();
    final DateTime? until = _followUntil;
    final List<LinkedTvReadModel> waiting = _list().where(_waiting).toList();
    if (waiting.isEmpty || until == null || now.isAfter(until)) {
      _follow?.cancel();
      _follow = null;
      return;
    }
    for (final LinkedTvReadModel tv in waiting) {
      await _refresh(tv.tvId, now: now);
      if (isClosed) return;
    }
    _show();
  }

  @override
  Future<void> close() {
    _follow?.cancel();
    return super.close();
  }

  Future<void> scan() async {
    if (_shown.busy) return;
    final DeviceScanReadModel read = await _scan();
    if (isClosed) return;
    switch (read.result) {
      case ScanResultEnum.found:
        await link(read.text);
      case ScanResultEnum.cancelled:
        return;
      case ScanResultEnum.unavailable:
        emit(
          TvsShownState(
            tvs: _list(),
            result: LinkResultEnum.noCamera,
            canScan: _scan.canScan,
          ),
        );
    }
  }

  Future<void> link(String text) async {
    emit(TvsShownState(tvs: _list(), busy: true, canScan: _scan.canScan));
    final LinkResultEnum result = await _link(text);
    if (isClosed) return;
    final String? tvId = RemoteRules.parse(text)?.tvId;
    final LinkedTvReadModel? added = _list()
        .where((LinkedTvReadModel t) => t.tvId == tvId)
        .firstOrNull;
    emit(
      TvsShownState(
        tvs: _list(),
        result: result,
        code: result == LinkResultEnum.sent
            ? added?.code ?? CharConstants.empty
            : CharConstants.empty,
        canScan: _scan.canScan,
      ),
    );
    _watch();
  }

  Future<void> forget(String tvId) async {
    await _forget(tvId);
    _show();
  }

  void rename(String tvId, String name) {
    _rename(tvId, name);
    _show();
  }

  void _show({bool? busy}) {
    if (isClosed) return;
    final TvsShownState s = _shown;
    final List<LinkedTvReadModel> tvs = _list();
    final bool answered =
        s.code.isNotEmpty &&
        !tvs.any((LinkedTvReadModel t) => t.code == s.code && _waiting(t));
    emit(
      TvsShownState(
        tvs: tvs,
        result: answered ? null : s.result,
        code: answered ? CharConstants.empty : s.code,
        busy: busy ?? s.busy,
        canScan: s.canScan,
      ),
    );
  }
}
