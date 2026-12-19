import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_inbox_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Reads what phones sent this TV, at most every `RemoteRules.checkEvery`
/// (`force`: now, from the phone screen); a TV with no phone and no open
/// pairing asks nothing at all.
///
/// A request to be paired counts only while pairing is open, sealed with the
/// QR's key, from a phone the TV does not know yet, and while there is room
/// (`RemoteRules.maxWaiting`). A change counts only from a paired phone,
/// sealed with that phone's key, and newer than its last one (a copy played
/// back is ignored). A phone that leaves, with its own key, is taken off.
/// Changes are held until a caller takes them with `apply`
/// (the board applies them; the phone screen only looks for new phones).
@lazySingleton
final class TakeRemoteUseCase {
  TakeRemoteUseCase(this._store, this._cipher, this._mailbox);

  final RemoteStoreInterface _store;
  final RemoteCipherInterface _cipher;
  final RemoteMailboxInterface _mailbox;
  final Map<String, Object?> _held = <String, Object?>{};
  DateTime _nextAt = DateTime.fromMillisecondsSinceEpoch(0);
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
        switch (m.kind) {
          case RemoteMessageEnum.join:
            final RemoteTvReadModel? added = _join(next, m, now);
            if (added != null) {
              next = added;
              joined = true;
            }
          case RemoteMessageEnum.set:
            next = _set(next, m);
          case RemoteMessageEnum.leave:
            next = _leave(next, m);
        }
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

  RemoteTvReadModel? _join(
    RemoteTvReadModel tv,
    RemoteEnvelopeReadModel m,
    DateTime now,
  ) {
    if (!tv.pairingAt(now) ||
        tv.knows(m.phone) ||
        tv.waiting.length >= RemoteRules.maxWaiting) {
      return null;
    }
    final Map<String, Object?>? body = _cipher.open(m.body, secret: tv.pairKey);
    final String? key = body == null ? null : RemoteRules.readJoin(body);
    if (key == null) return null;
    return tv.copyWith(
      waiting: <RemotePhoneReadModel>[
        ...tv.waiting,
        RemotePhoneReadModel(
          id: m.phone,
          key: key,
          code: _cipher.code(key),
          since: now,
        ),
      ],
    );
  }

  RemoteTvReadModel _leave(RemoteTvReadModel tv, RemoteEnvelopeReadModel m) {
    final RemotePhoneReadModel? phone = _paired(tv, m.phone);
    final Map<String, Object?>? body = phone == null
        ? null
        : _cipher.openFrom(
            m.body,
            mySecret: tv.keys.secret,
            theirKey: phone.key,
          );
    final int? seq = body == null ? null : RemoteRules.readLeave(body);
    if (phone == null || seq == null || seq <= phone.seq) return tv;
    return tv.copyWith(
      phones: <RemotePhoneReadModel>[
        for (final RemotePhoneReadModel p in tv.phones)
          if (p.id != phone.id) p,
      ],
    );
  }

  static RemotePhoneReadModel? _paired(RemoteTvReadModel tv, String id) =>
      tv.phones.where((RemotePhoneReadModel p) => p.id == id).firstOrNull;

  RemoteTvReadModel _set(RemoteTvReadModel tv, RemoteEnvelopeReadModel m) {
    final RemotePhoneReadModel? phone = _paired(tv, m.phone);
    if (phone == null) return tv;
    final Map<String, Object?>? body = _cipher.openFrom(
      m.body,
      mySecret: tv.keys.secret,
      theirKey: phone.key,
    );
    final ({int seq, Map<String, Object?> patch})? change = body == null
        ? null
        : RemoteRules.readSet(body);
    if (change == null || change.seq <= phone.seq) return tv;
    _held.addAll(change.patch);
    return tv.copyWith(
      phones: <RemotePhoneReadModel>[
        for (final RemotePhoneReadModel p in tv.phones)
          p.id == phone.id ? p.withSeq(change.seq) : p,
      ],
    );
  }
}
