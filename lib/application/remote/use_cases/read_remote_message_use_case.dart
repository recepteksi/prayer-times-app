import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_cipher_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_message_result_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_tv_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_rules.dart';

/// Reads one message a phone sent the TV. A request to be paired counts only
/// while pairing is open, sealed with the QR's key, from a phone the TV does
/// not know yet, and while there is room (`RemoteRules.maxWaiting`). A change
/// counts only from a paired phone, sealed with that phone's key, and newer
/// than its last one (a copy played back is ignored). A phone that leaves,
/// with its own key, is taken off. Anything else leaves the TV as it was.
@injectable
final class ReadRemoteMessageUseCase {
  const ReadRemoteMessageUseCase(this._cipher);

  final RemoteCipherInterface _cipher;

  RemoteMessageResultReadModel call(
    RemoteTvReadModel tv,
    RemoteEnvelopeReadModel m,
    DateTime now,
  ) => switch (m.kind) {
    RemoteMessageEnum.join => _join(tv, m, now),
    RemoteMessageEnum.set => _set(tv, m),
    RemoteMessageEnum.leave => _leave(tv, m),
  };

  RemoteMessageResultReadModel _join(
    RemoteTvReadModel tv,
    RemoteEnvelopeReadModel m,
    DateTime now,
  ) {
    final RemoteMessageResultReadModel same = RemoteMessageResultReadModel(
      tv: tv,
    );
    if (!tv.pairingAt(now) ||
        tv.knows(m.phone) ||
        tv.waiting.length >= RemoteRules.maxWaiting) {
      return same;
    }
    final Map<String, Object?>? body = _cipher.open(m.body, secret: tv.pairKey);
    final String? key = body == null ? null : RemoteRules.readJoin(body);
    if (key == null) return same;
    final RemotePhoneReadModel phone = RemotePhoneReadModel(
      id: m.phone,
      key: key,
      code: _cipher.code(key),
      since: now,
    );
    return RemoteMessageResultReadModel(
      tv: tv.copyWith(waiting: <RemotePhoneReadModel>[...tv.waiting, phone]),
      joined: true,
    );
  }

  RemoteMessageResultReadModel _set(
    RemoteTvReadModel tv,
    RemoteEnvelopeReadModel m,
  ) {
    final (RemotePhoneReadModel, Map<String, Object?>)? from = _from(tv, m);
    final ({int seq, Map<String, Object?> patch})? change = from == null
        ? null
        : RemoteRules.readSet(from.$2);
    if (from == null || change == null || change.seq <= from.$1.seq) {
      return RemoteMessageResultReadModel(tv: tv);
    }
    return RemoteMessageResultReadModel(
      tv: tv.copyWith(
        phones: <RemotePhoneReadModel>[
          for (final RemotePhoneReadModel p in tv.phones)
            p.id == from.$1.id ? p.withSeq(change.seq) : p,
        ],
      ),
      patch: change.patch,
    );
  }

  RemoteMessageResultReadModel _leave(
    RemoteTvReadModel tv,
    RemoteEnvelopeReadModel m,
  ) {
    final (RemotePhoneReadModel, Map<String, Object?>)? from = _from(tv, m);
    final int? seq = from == null ? null : RemoteRules.readLeave(from.$2);
    if (from == null || seq == null || seq <= from.$1.seq) {
      return RemoteMessageResultReadModel(tv: tv);
    }
    return RemoteMessageResultReadModel(
      tv: tv.copyWith(
        phones: <RemotePhoneReadModel>[
          for (final RemotePhoneReadModel p in tv.phones)
            if (p.id != from.$1.id) p,
        ],
      ),
    );
  }

  (RemotePhoneReadModel, Map<String, Object?>)? _from(
    RemoteTvReadModel tv,
    RemoteEnvelopeReadModel m,
  ) {
    final RemotePhoneReadModel? phone = tv.phones
        .where((RemotePhoneReadModel p) => p.id == m.phone)
        .firstOrNull;
    if (phone == null) return null;
    final Map<String, Object?>? body = _cipher.openFrom(
      m.body,
      mySecret: tv.keys.secret,
      theirKey: phone.key,
    );
    return body == null ? null : (phone, body);
  }
}
