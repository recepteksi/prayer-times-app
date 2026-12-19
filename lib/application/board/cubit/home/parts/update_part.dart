import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/board/cubit/home/home_cubit.dart';
import 'package:prayer_times_tv/application/device/use_cases/check_online_use_case.dart';
import 'package:prayer_times_tv/application/update/use_cases/check_app_update_use_case.dart';
import 'package:prayer_times_tv/application/update/use_cases/open_store_update_use_case.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/board/enums/board_message_enum.dart';
import 'package:prayer_times_tv/domain/board/read_models/board_message_read_model.dart';
import 'package:prayer_times_tv/domain/update/enums/update_result_enum.dart';
import 'package:prayer_times_tv/domain/update/read_models/update_check_read_model.dart';
import 'package:prayer_times_tv/domain/update/rules/update_rules.dart';

/// App updates. [maybeCheck] (each new minute) looks for one by itself
/// (`UpdateRules`: not near a prayer, not too often). [checkNow]: the menu's
/// "check for an app update" (a Google Play / App Store copy only asks its
/// store; [openStore] opens the store). When it fails, the connection is
/// checked at that moment: "check the internet" only when there is none,
/// else "the server or store did not answer" with the reason.
@injectable
class UpdatePart {
  UpdatePart(this._checkUpdate, this._openStoreUpdate, this._online);

  final CheckAppUpdateUseCase _checkUpdate;
  final OpenStoreUpdateUseCase _openStoreUpdate;
  final CheckOnlineUseCase _online;
  late final HomeCubit _home;
  DateTime _nextUpdateAt = DateTime.now().add(UpdateRules.firstCheckAfter);

  void attach(HomeCubit home) => _home = home;

  Future<void> maybeCheck() async {
    final DateTime now = _home.now;
    if (_home.state.status.checkingUpdate ||
        _home.state.status.updateInstalling ||
        DateTime.now().isBefore(_nextUpdateAt) ||
        UpdateRules.nearPrayer(
          _home.state.board.today.minutes,
          now.hour * Duration.minutesPerHour + now.minute,
        )) {
      return;
    }
    if (await _online()) await _update(manual: false);
  }

  Future<void> openStore() async {
    if (!await _openStoreUpdate() && !_home.isClosed) {
      _home.say(const BoardMessageReadModel(BoardMessageEnum.storeNotOpened));
    }
  }

  Future<void> checkNow() async {
    if (_home.state.status.checkingUpdate) return;
    await _update(manual: true);
  }

  Future<void> _update({required bool manual}) async {
    _home.emitStatus(_home.state.status.copyWith(checkingUpdate: true));
    if (manual) {
      _home.say(const BoardMessageReadModel(BoardMessageEnum.checkingUpdate));
    }
    final UpdateCheckReadModel r = await _checkUpdate(force: manual);
    if (_home.isClosed) return;
    if (r.result == UpdateResultEnum.notConfigured) {
      _home.emitStatus(_home.state.status.copyWith(checkingUpdate: false));
      if (manual) {
        _home.say(
          const BoardMessageReadModel(BoardMessageEnum.updateNotConfigured),
        );
      }
      return;
    }
    _nextUpdateAt = DateTime.now().add(
      r.result == UpdateResultEnum.error
          ? UpdateRules.retryAfter
          : UpdateRules.checkEvery,
    );
    _show(r);
    final bool offline =
        manual && r.result == UpdateResultEnum.error && !await _online();
    if (_home.isClosed) return;
    if (manual ||
        r.result == UpdateResultEnum.needsPermission ||
        r.result == UpdateResultEnum.blocked) {
      _home.say(_message(r, offline: offline));
    }
    if (r.result == UpdateResultEnum.installing) {
      Future<void>.delayed(UpdateRules.installTimeout, () {
        if (!_home.isClosed) {
          _home.emitStatus(
            _home.state.status.copyWith(updateInstalling: false),
          );
        }
      });
    }
  }

  void _show(UpdateCheckReadModel r) {
    _home.emitStatus(
      _home.state.status.copyWith(
        checkingUpdate: false,
        updateInstalling: r.result == UpdateResultEnum.installing,
        updateNeedsPermission: r.result == UpdateResultEnum.needsPermission,
        storeVersion: r.result == UpdateResultEnum.inStore
            ? r.version
            : r.result == UpdateResultEnum.none
            ? CharConstants.empty
            : null,
      ),
    );
    _home.emitBoard(settings: _home.settings);
  }

  static BoardMessageReadModel _message(
    UpdateCheckReadModel r, {
    required bool offline,
  }) => BoardMessageReadModel(
    switch (r.result) {
      UpdateResultEnum.none => BoardMessageEnum.appUpToDate,
      UpdateResultEnum.installing => BoardMessageEnum.updateInstalling,
      UpdateResultEnum.needsPermission =>
        BoardMessageEnum.updateNeedsPermission,
      UpdateResultEnum.blocked => BoardMessageEnum.updateBlocked,
      UpdateResultEnum.inStore => BoardMessageEnum.updateInStore,
      UpdateResultEnum.error when !offline =>
        BoardMessageEnum.updateCheckFailed,
      UpdateResultEnum.error ||
      UpdateResultEnum.notConfigured => BoardMessageEnum.updateFailed,
    },
    detail: r.version,
    reason: r.result == UpdateResultEnum.inStore ? r.store.name : r.why,
  );
}
