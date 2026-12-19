import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/remote/use_cases/forget_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/link_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/list_tvs_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/refresh_tv_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/remote/enums/link_result_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

part 'tvs_state.dart';

/// The phone's list of TVs. [refresh] asks every TV for its last report
/// (on opening, and from the screen's button); [link] adds a TV from its
/// pairing link (scanned, opened from the site, or pasted); [forget] takes one
/// off the phone.
@injectable
class TvsCubit extends Cubit<TvsState> {
  TvsCubit(this._list, this._link, this._refresh, this._forget)
    : super(TvsShownState(tvs: _list()));

  final ListTvsUseCase _list;
  final LinkTvUseCase _link;
  final RefreshTvUseCase _refresh;
  final ForgetTvUseCase _forget;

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
  }

  Future<void> link(String text) async {
    emit(TvsShownState(tvs: _list(), busy: true));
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
      ),
    );
  }

  Future<void> forget(String tvId) async {
    await _forget(tvId);
    _show();
  }

  void _show({bool? busy}) {
    if (isClosed) return;
    final TvsShownState s = _shown;
    emit(
      TvsShownState(
        tvs: _list(),
        result: s.result,
        code: s.code,
        busy: busy ?? s.busy,
      ),
    );
  }
}
