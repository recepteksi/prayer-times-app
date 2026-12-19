import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Reads what a TV last reported to this phone and keeps it: its settings,
/// place and the last change it applied (the phone is then linked), or that
/// it declined or removed this phone. A report that does not open with this
/// phone's keys is ignored. Gives the TV as now known (unchanged when the TV
/// has not reported yet or the site cannot be reached), null for a TV the
/// phone does not have.
@injectable
final class RefreshTvUseCase {
  const RefreshTvUseCase(this._store, this._cipher, this._mailbox);

  final RemoteStoreInterface _store;
  final RemoteCipherInterface _cipher;
  final RemoteMailboxInterface _mailbox;

  Future<LinkedTvReadModel?> call(String tvId, {required DateTime now}) async {
    final LinkedTvReadModel? tv = _find(tvId);
    if (tv == null) return null;
    final String? sealed = await _mailbox.state(tv.tvId, tv.phoneId);
    final Map<String, Object?>? body = sealed == null
        ? null
        : _cipher.openFrom(
            sealed,
            mySecret: tv.keys.secret,
            theirKey: tv.tvKey,
          );
    if (body == null) return tv;
    final LinkedTvReadModel latest = _find(tvId) ?? tv;
    final ({int applied, Map<String, Object?> settings, String label})? state =
        RemoteRules.readState(body);
    final LinkedTvReadModel next = RemoteRules.readGone(body)
        ? latest.copyWith(status: LinkedTvStatusEnum.removed, checkedAt: now)
        : state == null
        ? latest
        : latest.copyWith(
            status: LinkedTvStatusEnum.linked,
            applied: state.applied,
            settings: state.settings,
            pending: state.applied >= latest.seq
                ? const <String, Object?>{}
                : latest.pending,
            label: state.label,
            lan: RemoteRules.readLan(body),
            checkedAt: now,
          );
    _store.saveTvs(<LinkedTvReadModel>[
      for (final LinkedTvReadModel t in _store.tvs()) t.tvId == tvId ? next : t,
    ]);
    return next;
  }

  LinkedTvReadModel? _find(String tvId) =>
      _store.tvs().where((LinkedTvReadModel t) => t.tvId == tvId).firstOrNull;
}
