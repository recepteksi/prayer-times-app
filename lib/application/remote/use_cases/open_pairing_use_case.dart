import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Opens pairing on the TV for `RemoteRules.pairFor` with a new pairing key
/// (a QR photographed earlier no longer works). The first time, the TV makes
/// its id, token and keys and keeps them. Gives the link for the QR, or null
/// when the site cannot be reached (the TV must be online to pair).
@injectable
final class OpenPairingUseCase {
  const OpenPairingUseCase(this._store, this._cipher, this._mailbox);

  final RemoteStoreInterface _store;
  final RemoteCipherInterface _cipher;
  final RemoteMailboxInterface _mailbox;

  Future<String?> call({required DateTime now}) async {
    final RemoteTvReadModel tv =
        (_store.tv() ??
                RemoteTvReadModel(
                  id: _cipher.newId(),
                  token: _cipher.newSecret(),
                  keys: _cipher.newKeys(),
                ))
            .copyWith(
              pairKey: _cipher.newSecret(),
              pairUntil: now.add(RemoteRules.pairFor),
            );
    _store.saveTv(tv);
    if (!await _mailbox.register(tv.id, tv.token)) return null;
    return _mailbox.pairLink(
      RemoteLinkReadModel(tvId: tv.id, tvKey: tv.keys.key, pairKey: tv.pairKey),
    );
  }
}
