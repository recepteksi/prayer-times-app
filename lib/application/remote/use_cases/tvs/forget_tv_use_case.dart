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

/// Removes a TV and this phone's keys for it from the phone. A linked TV is
/// told first, sealed with this phone's key, so it takes the phone off its own
/// list at its next minute (offline, the owner can still remove the phone on
/// the TV).
@injectable
final class ForgetTvUseCase {
  const ForgetTvUseCase(this._store, this._cipher, this._mailbox);

  final RemoteStoreInterface _store;
  final RemoteCipherInterface _cipher;
  final RemoteMailboxInterface _mailbox;

  Future<void> call(String tvId) async {
    final LinkedTvReadModel? tv = _store
        .tvs()
        .where((LinkedTvReadModel t) => t.tvId == tvId)
        .firstOrNull;
    if (tv != null && tv.status == LinkedTvStatusEnum.linked) {
      await _mailbox.send(
        tvId,
        RemoteEnvelopeReadModel(
          phone: tv.phoneId,
          kind: RemoteMessageEnum.leave,
          body: _cipher.sealFor(
            RemoteRules.leave(tv.seq + ValueConstants.one),
            mySecret: tv.keys.secret,
            theirKey: tv.tvKey,
          ),
        ),
      );
    }
    _store.saveTvs(<LinkedTvReadModel>[
      for (final LinkedTvReadModel t in _store.tvs())
        if (t.tvId != tvId) t,
    ]);
  }
}
