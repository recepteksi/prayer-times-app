import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Sends a change (`settings.json` keys and values) to a linked TV, sealed
/// for that TV with the next change number, and keeps it as pending until the
/// TV reports it done. False when the TV is not linked or the site cannot be
/// reached (nothing is kept).
@injectable
final class ChangeTvUseCase {
  const ChangeTvUseCase(this._store, this._cipher, this._mailbox);

  final RemoteStoreInterface _store;
  final RemoteCipherInterface _cipher;
  final RemoteMailboxInterface _mailbox;

  Future<bool> call(String tvId, Map<String, Object?> patch) async {
    final LinkedTvReadModel? tv = _store
        .tvs()
        .where((LinkedTvReadModel t) => t.tvId == tvId)
        .firstOrNull;
    if (tv == null || tv.status != LinkedTvStatusEnum.linked) return false;
    final int seq = tv.seq + ValueConstants.one;
    final bool sent = await _mailbox.send(
      tvId,
      RemoteEnvelopeReadModel(
        phone: tv.phoneId,
        kind: RemoteMessageEnum.set,
        body: _cipher.sealFor(
          RemoteRules.set(seq, patch),
          mySecret: tv.keys.secret,
          theirKey: tv.tvKey,
        ),
      ),
    );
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
