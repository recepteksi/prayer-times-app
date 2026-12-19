import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/remote/use_cases/listen_lan_use_case.dart';
import 'package:prayer_times_tv/application/remote/use_cases/read_remote_message_use_case.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_inbox_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_message_result_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Reads what phones sent this TV, at most every `RemoteRules.checkEvery`,
/// every `RemoteRules.hotCheck` for `RemoteRules.hotFor` after a message
/// (`force`: now, from the phone screen); a TV with no phone and no open
/// pairing asks nothing at all. Messages heard on the local network
/// (`ListenLanUseCase`, kept open while the TV has phones) are read at the
/// next second, without asking the site. [due] is the board's cheap
/// per-second question: is a turn due (no file is read for it)?
///
/// Each message is read by `ReadRemoteMessageUseCase` (which ones count).
/// Changes are held until a caller takes them with `apply`
/// (the board applies them; the phone screen only looks for new phones).
@lazySingleton
final class TakeRemoteUseCase {
  TakeRemoteUseCase(this._store, this._mailbox, this._read, this._lan);

  final RemoteStoreInterface _store;
  final RemoteMailboxInterface _mailbox;
  final ReadRemoteMessageUseCase _read;
  final ListenLanUseCase _lan;
  DateTime _hotUntil = DateTime.fromMillisecondsSinceEpoch(ValueConstants.zero);
  final Map<String, Object?> _held = <String, Object?>{};
  DateTime _nextAt = DateTime.fromMillisecondsSinceEpoch(ValueConstants.zero);
  bool _running = false;

  Future<RemoteInboxReadModel> call({
    required DateTime now,
    bool force = false,
    bool apply = true,
  }) async {
    final bool timed = force || !now.isBefore(_nextAt);
    if (_running || (!timed && !_lan.hasMail)) return _out(apply: apply);
    if (timed) _nextAt = now.add(_every(now));
    final RemoteTvReadModel? tv = _store.tv();
    if (tv == null || !tv.busyAt(now)) {
      await _lan.keep(on: false, now: now);
      return _out(apply: apply);
    }
    _running = true;
    try {
      await _lan.keep(on: tv.phones.isNotEmpty, now: now);
      final List<RemoteEnvelopeReadModel> messages = <RemoteEnvelopeReadModel>[
        ..._lan.takeAll(),
        if (timed) ...?await _mailbox.take(tv.id, tv.token),
      ];
      if (messages.isEmpty) return _out(apply: apply);
      _hotUntil = now.add(RemoteRules.hotFor);
      _nextAt = now.add(RemoteRules.hotCheck);
      final RemoteTvReadModel before = _store.tv() ?? tv;
      RemoteTvReadModel next = before;
      bool joined = false;
      for (final RemoteEnvelopeReadModel m in messages) {
        final RemoteMessageResultReadModel r = _read(next, m, now);
        joined = joined || r.joined;
        _held.addAll(r.patch);
        next = r.tv;
      }
      if (next != before) _store.saveTv(next);
      return _out(apply: apply, joined: joined);
    } finally {
      _running = false;
    }
  }

  bool due(DateTime now) =>
      !_running && (_lan.hasMail || !now.isBefore(_nextAt));

  Duration _every(DateTime now) =>
      now.isBefore(_hotUntil) ? RemoteRules.hotCheck : RemoteRules.checkEvery;

  RemoteInboxReadModel _out({required bool apply, bool joined = false}) {
    final Map<String, Object?> patch = Map<String, Object?>.of(_held);
    if (apply) _held.clear();
    return RemoteInboxReadModel(patch: patch, joined: joined);
  }
}
