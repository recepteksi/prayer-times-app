import 'package:prayer_times_tv/core/base/base_read_model.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_keys_read_model.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_phone_read_model.dart';

/// This TV's side of the phone link, made the first time pairing opens: its
/// [id] at the site, the [token] only it uses to read its messages, its
/// [keys]. While a pairing is open ([pairingAt]) the [pairKey] from its QR
/// seals requests to be paired; [waiting] phones asked and wait for the owner,
/// [phones] were accepted, and [gone] were declined or removed and are told so
/// at the next report. [busyAt] says the site must be asked: a pairing is
/// open, a phone is paired, or a phone still has to hear it was removed.
final class RemoteTvReadModel extends BaseReadModel {
  const RemoteTvReadModel({
    required this.id,
    required this.token,
    required this.keys,
    this.pairKey = CharConstants.empty,
    this.pairUntil,
    this.phones = const <RemotePhoneReadModel>[],
    this.waiting = const <RemotePhoneReadModel>[],
    this.gone = const <RemotePhoneReadModel>[],
  });

  final String id;
  final String token;
  final RemoteKeysReadModel keys;
  final String pairKey;
  final DateTime? pairUntil;
  final List<RemotePhoneReadModel> phones;
  final List<RemotePhoneReadModel> waiting;
  final List<RemotePhoneReadModel> gone;

  bool pairingAt(DateTime now) {
    final DateTime? until = pairUntil;
    return pairKey.isNotEmpty && until != null && now.isBefore(until);
  }

  bool busyAt(DateTime now) =>
      pairingAt(now) || phones.isNotEmpty || gone.isNotEmpty;

  bool knows(String phoneId) => <RemotePhoneReadModel>[
    ...phones,
    ...waiting,
    ...gone,
  ].any((RemotePhoneReadModel p) => p.id == phoneId);

  RemoteTvReadModel copyWith({
    String? pairKey,
    DateTime? pairUntil,
    bool closePairing = false,
    List<RemotePhoneReadModel>? phones,
    List<RemotePhoneReadModel>? waiting,
    List<RemotePhoneReadModel>? gone,
  }) => RemoteTvReadModel(
    id: id,
    token: token,
    keys: keys,
    pairKey: closePairing ? CharConstants.empty : pairKey ?? this.pairKey,
    pairUntil: closePairing ? null : pairUntil ?? this.pairUntil,
    phones: phones ?? this.phones,
    waiting: closePairing
        ? const <RemotePhoneReadModel>[]
        : waiting ?? this.waiting,
    gone: gone ?? this.gone,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    token,
    keys,
    pairKey,
    pairUntil,
    phones,
    waiting,
    gone,
  ];
}
