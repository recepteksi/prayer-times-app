import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_lan_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Sends a change (`settings.json` keys and values) to a linked TV, sealed
/// for that TV with the next change number, and keeps it as pending until the
/// TV reports it done. It goes straight to the TV when the TV said where it
/// listens on this network, else (or when that fails) through the site.
/// False when the TV is not linked or the site cannot be
/// reached (nothing is kept). One change at a time, in the order they were
/// made ([_sending]): the TV drops a number it has already seen.
@injectable
final class ChangeTvUseCase {
  ChangeTvUseCase(this._store, this._cipher, this._mailbox, this._lan);

  final RemoteStoreInterface _store;
  final RemoteCipherInterface _cipher;
  final RemoteMailboxInterface _mailbox;
  final RemoteLanInterface _lan;
  Future<bool> _sending = Future<bool>.value(true);

  Future<bool> call(String tvId, Map<String, Object?> patch) {
    final Future<bool> before = _sending;
    return _sending = before.then((_) => _send(tvId, patch));
  }

  Future<bool> _send(String tvId, Map<String, Object?> patch) async {
    final LinkedTvReadModel? tv = _store
        .tvs()
        .where((LinkedTvReadModel t) => t.tvId == tvId)
        .firstOrNull;
    if (tv == null || tv.status != LinkedTvStatusEnum.linked) return false;
    final int seq = tv.seq + ValueConstants.one;
    final RemoteEnvelopeReadModel message = RemoteEnvelopeReadModel(
      phone: tv.phoneId,
      kind: RemoteMessageEnum.set,
      body: _cipher.sealFor(
        RemoteRules.set(seq, patch),
        mySecret: tv.keys.secret,
        theirKey: tv.tvKey,
      ),
    );
    final bool sent =
        (tv.lan.isNotEmpty && await _lan.send(tv.lan, message)) ||
        await _mailbox.send(tvId, message);
    if (!sent) return false;
    _store.saveTvs(<LinkedTvReadModel>[
      for (final LinkedTvReadModel t in _store.tvs())
        t.tvId == tvId
            ? t.copyWith(
                seq: seq,
                pending: <String, Object?>{...t.pending, ...patch},
              )
            : t,
    ]);
    return true;
  }
}
