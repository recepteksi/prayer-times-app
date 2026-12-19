import 'dart:convert';

import 'package:prayer_times_tv/domain/remote/enums/remote_message_enum.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';

/// The short way between a phone and its TV on the same network (owner
/// 2026-12-19: the TV got a phone's change too late through the site).
///
/// While it has phones a TV listens on [port] (or one of the [ports] after
/// it) at [path] and tells its phones its [address] (`ip:port`, a private
/// IPv4 address only) inside its sealed state. A phone posts the same sealed
/// envelope it would leave at the site ([encode]) and waits at most [wait];
/// any failure falls back to the site. [read] (the decoded JSON) takes only a change or a leave
/// (pairing always goes through the site) in the site's shape and size, so a
/// stranger on the network can send nothing the TV would open: every body is
/// still sealed for the TV and numbered. At most [maxHeard] wait unread.
abstract final class RemoteLanRules {
  static const int port = 47800;
  static const int ports = 5;
  static const String path = '/remote';
  static const String scheme = 'http://';
  static const Duration wait = Duration(seconds: 2);
  static const int maxBody = 6000;
  static const int maxBytes = 8192;
  static const int maxHeard = 50;
  static const int _idLength = 22;

  static final RegExp _private = RegExp(
    r'^(10\.\d{1,3}|192\.168|172\.(1[6-9]|2\d|3[01]))\.\d{1,3}\.\d{1,3}$',
  );
  static final RegExp _address = RegExp(r'^([\d.]+):(\d{2,5})$');
  static final RegExp _body = RegExp(r'^[A-Za-z0-9_-]+$');
  static const List<RemoteMessageEnum> _kinds = <RemoteMessageEnum>[
    RemoteMessageEnum.set,
    RemoteMessageEnum.leave,
  ];

  static bool isPrivate(String ip) => _private.hasMatch(ip);

  static String address(String ip, int port) =>
      isPrivate(ip) ? '$ip:$port' : '';

  static bool isAddress(String a) => switch (_address.firstMatch(a)) {
    final RegExpMatch m => isPrivate(m.group(1)!),
    null => false,
  };

  static String url(String address) => '$scheme$address$path';

  static String encode(RemoteEnvelopeReadModel m) => jsonEncode(map(m));

  static Map<String, Object?> map(RemoteEnvelopeReadModel m) =>
      <String, Object?>{'p': m.phone, 'k': m.kind.name, 'b': m.body};

  static RemoteEnvelopeReadModel? envelope(Object? m) => switch (m) {
    {'p': final String p, 'k': final String k, 'b': final String b} =>
      switch (RemoteMessageEnum.values
          .where((RemoteMessageEnum e) => e.name == k)
          .firstOrNull) {
        final RemoteMessageEnum kind => RemoteEnvelopeReadModel(
          phone: p,
          kind: kind,
          body: b,
        ),
        null => null,
      },
    _ => null,
  };

  static RemoteEnvelopeReadModel? read(Object? json) {
    final RemoteEnvelopeReadModel? m = envelope(json);
    final bool fits =
        m != null &&
        _kinds.contains(m.kind) &&
        m.phone.length == _idLength &&
        _body.hasMatch(m.phone) &&
        m.body.length <= maxBody &&
        _body.hasMatch(m.body);
    return fits ? m : null;
  }
}
