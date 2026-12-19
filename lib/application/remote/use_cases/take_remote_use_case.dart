import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/application/remote/use_cases/read_remote_message_use_case.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_inbox_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_message_result_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Reads what phones sent this TV, at most every `RemoteRules.checkEvery`
/// (`force`: now, from the phone screen); a TV with no phone and no open
/// pairing asks nothing at all.
///
/// Each message is read by `ReadRemoteMessageUseCase` (which ones count).
/// Changes are held until a caller takes them with `apply`
/// (the board applies them; the phone screen only looks for new phones).
@lazySingleton
final class TakeRemoteUseCase {
  TakeRemoteUseCase(this._store, this._mailbox, this._read);

  final RemoteStoreInterface _store;
  final RemoteMailboxInterface _mailbox;
  final ReadRemoteMessageUseCase _read;
  final Map<String, Object?> _held = <String, Object?>{};
  DateTime _nextAt = DateTime.fromMillisecondsSinceEpoch(ValueConstants.zero);
  bool _running = false;

  Future<RemoteInboxReadModel> call({
    required DateTime now,
    bool force = false,
    bool apply = true,
  }) async {
    final RemoteTvReadModel? tv = _store.tv();
    if (tv == null ||
        !tv.busyAt(now) ||
        _running ||
        (!force && now.isBefore(_nextAt))) {
      return _out(apply: apply);
    }
    _nextAt = now.add(RemoteRules.checkEvery);
    _running = true;
    try {
      final List<RemoteEnvelopeReadModel>? messages = await _mailbox.take(
        tv.id,
        tv.token,
      );
      if (messages == null || messages.isEmpty) return _out(apply: apply);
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

  RemoteInboxReadModel _out({required bool apply, bool joined = false}) {
    final Map<String, Object?> patch = Map<String, Object?>.of(_held);
    if (apply) _held.clear();
    return RemoteInboxReadModel(patch: patch, joined: joined);
  }
}
