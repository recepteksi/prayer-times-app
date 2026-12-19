import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/enums/link_result_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/linked_tv_status_enum.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_mailbox_interface.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_store_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/linked_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_link_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Adds a TV on the phone from its pairing link (the QR, opened in the app):
/// the phone makes its own id and keys for this TV, sends its public key
/// sealed with the QR's pairing key, and keeps the TV as waiting until the
/// owner accepts it on the TV (the code both screens show must match). A TV
/// already added is asked again with the same keys; one that removed this
/// phone is added anew.
@injectable
final class LinkTvUseCase {
  const LinkTvUseCase(this._store, this._cipher, this._mailbox);

  final RemoteStoreInterface _store;
  final RemoteCipherInterface _cipher;
  final RemoteMailboxInterface _mailbox;

  Future<LinkResultEnum> call(String text) async {
    final RemoteLinkReadModel? link = RemoteRules.parse(text);
    if (link == null) return LinkResultEnum.badLink;
    final List<LinkedTvReadModel> tvs = _store.tvs();
    final LinkedTvReadModel? known = tvs
        .where(
          (LinkedTvReadModel t) =>
              t.tvId == link.tvId && t.status != LinkedTvStatusEnum.removed,
        )
        .firstOrNull;
    final RemoteKeysReadModel keys = known?.keys ?? _cipher.newKeys();
    final LinkedTvReadModel tv =
        known ??
        LinkedTvReadModel(
          tvId: link.tvId,
          tvKey: link.tvKey,
          phoneId: _cipher.newId(),
          keys: keys,
          code: _cipher.code(keys.key),
        );
    final bool sent = await _mailbox.send(
      link.tvId,
      RemoteEnvelopeReadModel(
        phone: tv.phoneId,
        kind: RemoteMessageEnum.join,
        body: _cipher.seal(RemoteRules.join(keys.key), secret: link.pairKey),
      ),
    );
    if (!sent) return LinkResultEnum.offline;
    if (known == null) {
      _store.saveTvs(<LinkedTvReadModel>[
        for (final LinkedTvReadModel t in tvs)
          if (t.tvId != link.tvId) t,
        tv,
      ]);
    }
    return LinkResultEnum.sent;
  }
}
