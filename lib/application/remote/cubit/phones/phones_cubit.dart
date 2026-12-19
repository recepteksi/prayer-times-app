import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/remote/use_cases/answer_phone_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/close_pairing_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/open_pairing_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/publish_remote_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/read_remote_tv_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/remove_phone_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/take_remote_use_case.dart';
import 'package:prayer_times_tv/application/settings/use_cases/read_settings_use_case.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/settings/read_models/board_settings_read_model.dart';
import 'package:prayer_times_tv/domain/settings/rules/settings_map_rules.dart';

part 'phones_state.dart';

/// The TV's phone screen. [open] starts a pairing and makes its QR link;
/// [check] (every `RemoteRules.pairingCheck` while the screen is open, on the
/// board's clock) looks for phones that asked, leaving their changes for the
/// board; [accept], [decline] and [remove] answer for the owner and tell the
/// phones at once. Closing the screen ends the pairing (paired phones stay).
@injectable
class PhonesCubit extends Cubit<PhonesState> {
  PhonesCubit(
    this._open,
    this._close,
    this._take,
    this._publish,
    this._answer,
    this._remove,
    this._readTv,
    this._settings,
  ) : super(const PhonesShownState());

  final OpenPairingUseCase _open;
  final ClosePairingUseCase _close;
  final TakeRemoteUseCase _take;
  final PublishRemoteUseCase _publish;
  final AnswerPhoneUseCase _answer;
  final RemovePhoneUseCase _remove;
  final ReadRemoteTvUseCase _readTv;
  final ReadSettingsUseCase _settings;
  bool _checking = false;

  PhonesShownState get _shown => switch (state) {
    final PhonesShownState s => s,
  };

  Future<void> open() async {
    _show(const PhonesShownState());
    final String? link = await _open(now: DateTime.now());
    if (isClosed) return;
    final RemoteTvReadModel? tv = _readTv();
    _show(
      PhonesShownState(
        link: link,
        until: tv?.pairUntil,
        offline: link == null,
        waiting: tv?.waiting ?? const <RemotePhoneReadModel>[],
        phones: tv?.phones ?? const <RemotePhoneReadModel>[],
      ),
    );
  }

  Future<void> check(DateTime now) async {
    final PhonesShownState s = _shown;
    final DateTime? until = s.until;
    if (_checking || s.link == null || until == null) return;
    if (!now.isBefore(until)) {
      if (!s.expired) _list(expired: true);
      return;
    }
    _checking = true;
    try {
      await _take(now: now, force: true, apply: false);
    } finally {
      _checking = false;
    }
    if (!isClosed) _list();
  }

  Future<void> accept(String phoneId) => _then(_answer(phoneId, accept: true));

  Future<void> decline(String phoneId) =>
      _then(_answer(phoneId, accept: false));

  Future<void> remove(String phoneId) => _then(_remove(phoneId));

  Future<void> _then(bool changed) async {
    _list();
    if (!changed) return;
    final BoardSettingsReadModel s = _settings();
    await _publish(
      settings: SettingsMapRules.toMap(s),
      label: s.place.label,
      now: DateTime.now(),
      force: true,
    );
  }

  void _list({bool? expired}) {
    final RemoteTvReadModel? tv = _readTv();
    final PhonesShownState s = _shown;
    _show(
      PhonesShownState(
        link: s.link,
        until: s.until,
        offline: s.offline,
        expired: expired ?? s.expired,
        waiting: tv?.waiting ?? const <RemotePhoneReadModel>[],
        phones: tv?.phones ?? const <RemotePhoneReadModel>[],
      ),
    );
  }

  void _show(PhonesShownState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() {
    _close();
    return super.close();
  }
}
