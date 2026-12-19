import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:prayer_times_tv/core/base/base_service.dart';
import 'package:prayer_times_tv/core/constants/char_constants.dart';
import 'package:prayer_times_tv/core/constants/value_constants.dart';
import 'package:prayer_times_tv/domain/remote/interfaces/remote_lan_interface.dart';
import 'package:prayer_times_tv/domain/remote/read_models/remote_envelope_read_model.dart';
import 'package:prayer_times_tv/domain/remote/rules/remote_lan_rules.dart';
import 'package:prayer_times_tv/infrastructure/network/remote_lan_socket.dart';

/// `RemoteLanInterface` over plain HTTP on the local network: the TV binds
/// the first free port of `RemoteLanRules.ports`; every failure (no network,
/// a busy port, a browser, a broken request) is the quiet fallback, so the
/// site keeps carrying the message.
@LazySingleton(as: RemoteLanInterface)
class RemoteLanService extends BaseService implements RemoteLanInterface {
  RemoteLanSocket? _socket;

  @override
  Future<bool> open(
    void Function(RemoteEnvelopeReadModel message) heard,
  ) async {
    if (_socket != null) return true;
    for (int i = ValueConstants.zero; i < RemoteLanRules.ports; i++) {
      _socket = await guardOr<RemoteLanSocket?>(
        () => RemoteLanSocket.bind(
          RemoteLanRules.port + i,
          path: RemoteLanRules.path,
          maxBytes: RemoteLanRules.maxBytes,
          onBody: (String text) async => _take(text, heard),
          guard: (Future<void> Function() work) => guardOr<void>(work, null),
        ),
        null,
      );
      if (_socket != null) return true;
    }
    return false;
  }

  bool _take(String text, void Function(RemoteEnvelopeReadModel) heard) {
    final RemoteEnvelopeReadModel? m = RemoteLanRules.read(
      guardSyncOr<Object?>(() => jsonDecode(text), null),
    );
    if (m != null) heard(m);
    return m != null;
  }

  @override
  Future<String> address() async {
    final RemoteLanSocket? s = _socket;
    if (s == null) return CharConstants.empty;
    final String ip = await guardOr(
      () => RemoteLanSocket.ip(RemoteLanRules.isPrivate),
      CharConstants.empty,
    );
    return ip.isEmpty
        ? CharConstants.empty
        : RemoteLanRules.address(ip, s.port);
  }

  @override
  Future<void> close() async {
    final RemoteLanSocket? s = _socket;
    _socket = null;
    await guardOr<void>(() async => s?.close(), null);
  }

  @override
  Future<bool> send(String address, RemoteEnvelopeReadModel message) =>
      !RemoteLanRules.isAddress(address)
      ? Future<bool>.value(false)
      : guardOr(
          () => RemoteLanSocket.post(
            RemoteLanRules.url(address),
            RemoteLanRules.encode(message),
            RemoteLanRules.wait,
          ),
          false,
        );
}
